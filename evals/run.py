"""LLM evaluation for Snapplate ingredient identification (D21, ADR-011).

Runs every annotated photo N times against the current prompt and schema and
reports recall, extras, schema validity, photo-quality detection and latency.

Setup (once, from the repo root):
    python -m venv evals/.venv
    evals/.venv/Scripts/python -m pip install -r evals/requirements.txt

Usage:
    evals/.venv/Scripts/python evals/run.py                  # schema mode, 3 runs
    evals/.venv/Scripts/python evals/run.py --mode prompt    # format only in the prompt
    evals/.venv/Scripts/python evals/run.py --runs 1 --photos foto-01.jpg foto-09.jpg

Reads GEMINI_API_KEY from the .env at the repo root (never printed).
Photos come from evals/photos/ (ignored by git); annotations from evals/expected.json.
Results (JSON + Markdown summary) go to evals/results/ (ignored by git).
"""

import argparse
import base64
import json
import mimetypes
import statistics
import sys
import time
import unicodedata
import urllib.error
import urllib.request
from pathlib import Path

from jsonschema import Draft202012Validator

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
PHOTOS_DIR = HERE / "photos"
RESULTS_DIR = HERE / "results"
EXPECTED_FILE = HERE / "expected.json"
SCHEMA_FILE = HERE / "schema.json"
DEFAULT_PROMPT = HERE / "prompts" / "identify-ingredients-v3.txt"
DEFAULT_MODEL = "gemini-3.5-flash-lite"
GEMINI_BASE = "https://generativelanguage.googleapis.com/v1beta"

MIN_INTERVAL_S = 4.5  # free tier: 15 requests/min
RETRY_STATUSES = {429, 500, 502, 503, 504}
RETRY_WAITS_S = [5, 15, 30]


class UnavailableError(RuntimeError):
    """The provider was unavailable (rate limit / overload) after all retries."""


def load_env() -> dict:
    env = {}
    env_file = ROOT / ".env"
    if env_file.exists():
        for line in env_file.read_text(encoding="utf-8").splitlines():
            line = line.strip()
            if line and not line.startswith("#") and "=" in line:
                key, value = line.split("=", 1)
                env[key.strip()] = value.strip().strip('"').strip("'")
    return env


def post_json(url: str, headers: dict, body: dict, timeout: int = 120) -> dict:
    data = json.dumps(body).encode("utf-8")
    for attempt in range(len(RETRY_WAITS_S) + 1):
        request = urllib.request.Request(url, data=data, headers=headers, method="POST")
        request.add_header("Content-Type", "application/json")
        try:
            with urllib.request.urlopen(request, timeout=timeout) as response:
                return json.loads(response.read().decode("utf-8"))
        except urllib.error.HTTPError as error:
            detail = error.read().decode("utf-8", errors="replace")[:300]
            if error.code in RETRY_STATUSES:
                if attempt < len(RETRY_WAITS_S):
                    time.sleep(RETRY_WAITS_S[attempt])
                    continue
                raise UnavailableError(f"HTTP {error.code} after {attempt + 1} attempts: {detail}") from None
            raise RuntimeError(f"HTTP {error.code}: {detail}") from None
    raise AssertionError("unreachable")


def call_gemini(model: str, key: str, prompt: str, schema: dict | None, image_b64: str, mime: str) -> tuple[str, dict]:
    config = {"responseMimeType": "application/json", "temperature": 0}
    if schema is not None:
        config["responseJsonSchema"] = schema
    body = {
        "contents": [{"parts": [{"text": prompt}, {"inline_data": {"mime_type": mime, "data": image_b64}}]}],
        "generationConfig": config,
    }
    result = post_json(f"{GEMINI_BASE}/models/{model}:generateContent", {"x-goog-api-key": key}, body)
    return result["candidates"][0]["content"]["parts"][0]["text"], result.get("usageMetadata", {})


def normalize(name: str) -> str:
    text = unicodedata.normalize("NFKD", name.lower().strip())
    return "".join(c for c in text if not unicodedata.combining(c))


def score(found: list[str], expected: dict) -> dict:
    """Recall over expected ingredients (with synonyms) and the extras that match none."""
    found_norm = {normalize(f) for f in found}
    matched, missed, all_variants = [], [], set()
    for name, synonyms in expected["ingredients"].items():
        variants = {normalize(name), *(normalize(s) for s in synonyms)}
        all_variants |= variants
        if any(f in variants or any(v in f for v in variants) for f in found_norm):
            matched.append(name)
        else:
            missed.append(name)
    extra = sorted(f for f in found_norm if not (f in all_variants or any(v in f for v in all_variants)))
    return {
        "recall": round(len(matched) / (len(expected["ingredients"]) or 1), 3),
        "missed": missed,
        "extra": extra,
    }


def evaluate(text: str, validator: Draft202012Validator, expected: dict) -> dict:
    try:
        payload = json.loads(text)
    except json.JSONDecodeError as error:
        return {"status": "invalid_json", "errors": [str(error)]}
    errors = list(validator.iter_errors(payload))
    if errors:
        return {
            "status": "schema_error",
            "errors": [f"{'/'.join(map(str, e.path)) or '(raiz)'}: {e.message}"[:200] for e in errors[:10]],
        }
    names = [item["name"] for item in payload["ingredients"]]
    quality = payload["photoQuality"]["rating"]
    return {
        "status": "valid",
        "found": names,
        "photo_quality": quality,
        "photo_quality_reason": payload["photoQuality"]["reason"],
        "photo_quality_ok": quality == expected.get("photoQuality", "good"),
        **score(names, expected),
    }


def pct(value: float) -> str:
    return f"{value:.0%}"


def summarize(rows: list[dict], expected_all: dict, args, prompt_file: Path) -> str:
    valid = [r for r in rows if r["status"] == "valid"]
    answered = [r for r in rows if r["status"] in {"valid", "invalid_json", "schema_error"}]
    unavailable = sum(r["status"] == "unavailable" for r in rows)
    lines = [
        f"# Avaliação — {time.strftime('%Y-%m-%d %H:%M')}",
        "",
        f"- **Modelo:** `{args.model}` · **Modo:** `{args.mode}` · **Prompt:** `{prompt_file.name}` · **Corridas por foto:** {args.runs}",
        f"- **Chamadas:** {len(rows)} (indisponíveis: {unavailable})",
        f"- **Respostas válidas no schema:** {len(valid)}/{len(answered)}",
    ]
    if valid:
        run_means = []
        for run in range(1, args.runs + 1):
            mine = [r["recall"] for r in valid if r["run"] == run]
            if mine:
                run_means.append(statistics.mean(mine))
        spread = f" (por corrida: {', '.join(pct(m) for m in run_means)})" if len(run_means) > 1 else ""
        poor_expected = [r for r in valid if expected_all[r["photo"]].get("photoQuality") == "poor"]
        good_expected = [r for r in valid if expected_all[r["photo"]].get("photoQuality", "good") == "good"]
        multi = [r for r in valid if len(expected_all[r["photo"]]["ingredients"]) > 1]
        multi_line = (f" · **só fotos com vários itens:** {pct(statistics.mean(r['recall'] for r in multi))}"
                      if multi and len(multi) < len(valid) else "")
        lines += [
            f"- **Acerto médio (recall):** {pct(statistics.mean(r['recall'] for r in valid))}{spread}{multi_line}",
            f"- **Extras por resposta:** {statistics.mean(len(r['extra']) for r in valid):.1f}",
            f"- **Fotos más detetadas:** {sum(r['photo_quality'] == 'poor' for r in poor_expected)}/{len(poor_expected)}"
            f" · **falsos alarmes:** {sum(r['photo_quality'] == 'poor' for r in good_expected)}/{len(good_expected)}",
            f"- **Latência mediana:** {statistics.median(r['latency_s'] for r in valid):.1f} s",
            "",
            "| Foto | Acerto (mín–máx) | Extras | Qualidade (esperada → obtida) | Em falta (alguma corrida) |",
            "|---|---|---|---|---|",
        ]
        for photo in sorted({r["photo"] for r in rows}):
            mine = [r for r in valid if r["photo"] == photo]
            if not mine:
                lines.append(f"| {photo} | — | — | — | sem respostas válidas |")
                continue
            recalls = [r["recall"] for r in mine]
            missed = sorted({m for r in mine for m in r["missed"]})
            qualities = "/".join(r["photo_quality"] for r in mine)
            lines.append(
                f"| {photo} | {pct(statistics.mean(recalls))} ({pct(min(recalls))}–{pct(max(recalls))}) "
                f"| {statistics.mean(len(r['extra']) for r in mine):.1f} "
                f"| {expected_all[photo].get('photoQuality', 'good')} → {qualities} | {', '.join(missed) or '—'} |"
            )
        extras = sorted({e for r in valid for e in r["extra"]})
        lines += ["", f"**Extras a rever à mão:** {', '.join(extras) or '—'}"]
    problems = [r for r in rows if r["status"] != "valid"]
    if problems:
        lines += ["", "**Problemas:**"]
        lines += [f"- {r['photo']} (corrida {r['run']}): {r['status']} — {r['errors'][0][:120]}" for r in problems]
    return "\n".join(lines) + "\n"


def main() -> int:
    parser = argparse.ArgumentParser(description="Avaliação da identificação de ingredientes")
    parser.add_argument("--mode", choices=["schema", "prompt"], default="schema",
                        help="schema: JSON Schema enviado na API (ADR-010); prompt: formato só no texto")
    parser.add_argument("--runs", type=int, default=3, help="corridas por foto (por omissão 3)")
    parser.add_argument("--model", default=DEFAULT_MODEL)
    parser.add_argument("--prompt", type=Path, default=DEFAULT_PROMPT, help="ficheiro do prompt")
    parser.add_argument("--photos", nargs="*", help="só estas fotos (nomes de ficheiro)")
    parser.add_argument("--photos-dir", type=Path, default=PHOTOS_DIR,
                        help="pasta das fotos (por omissão evals/photos; ex.: variantes redimensionadas)")
    parser.add_argument("--rescore", type=Path,
                        help="recalcular um resultado .json com as anotações atuais, sem chamar a API")
    args = parser.parse_args()

    schema = json.loads(SCHEMA_FILE.read_text(encoding="utf-8"))
    validator = Draft202012Validator(schema)
    expected_all = {k: v for k, v in json.loads(EXPECTED_FILE.read_text(encoding="utf-8")).items() if not k.startswith("_")}

    if args.rescore:
        rows = json.loads(args.rescore.read_text(encoding="utf-8"))
        for row in rows:
            if "raw" in row:
                kept = {k: row[k] for k in ("run", "photo", "latency_s", "raw")}
                row.clear()
                row.update(kept, **evaluate(kept["raw"], validator, expected_all[kept["photo"]]))
        args.mode = args.rescore.stem.rsplit("-", 1)[-1]
        args.runs = max(r["run"] for r in rows)
        summary = summarize(rows, expected_all, args, args.prompt)
        args.rescore.with_suffix(".md").write_text(summary, encoding="utf-8")
        args.rescore.write_text(json.dumps(rows, ensure_ascii=False, indent=2), encoding="utf-8")
        print(summary)
        return 0

    key = load_env().get("GEMINI_API_KEY")
    if not key:
        print("GEMINI_API_KEY em falta no .env")
        return 1
    prompt = args.prompt.read_text(encoding="utf-8").strip()

    photos_dir = args.photos_dir
    photos = sorted(p for p in photos_dir.glob("*") if p.name in expected_all)
    if args.photos:
        photos = [p for p in photos if p.name in set(args.photos)]
    missing = sorted(set(expected_all) - {p.name for p in photos_dir.glob("*")})
    if missing:
        print(f"[aviso] anotadas mas sem foto em evals/photos/: {', '.join(missing)}")
    if not photos:
        print("Nenhuma foto para avaliar.")
        return 1

    images = {p.name: base64.b64encode(p.read_bytes()).decode("ascii") for p in photos}
    total = len(photos) * args.runs
    print(f"{total} chamadas ({len(photos)} fotos × {args.runs}), modo {args.mode}, ~{total * MIN_INTERVAL_S / 60:.0f} min no mínimo")

    rows, last_call = [], 0.0
    for run in range(1, args.runs + 1):
        for photo in photos:
            wait = MIN_INTERVAL_S - (time.monotonic() - last_call)
            if wait > 0:
                time.sleep(wait)
            last_call = time.monotonic()
            row = {"run": run, "photo": photo.name}
            started = time.perf_counter()
            try:
                text, usage = call_gemini(args.model, key, prompt, schema if args.mode == "schema" else None,
                                   images[photo.name], mimetypes.guess_type(photo.name)[0] or "image/jpeg")
                row["latency_s"] = round(time.perf_counter() - started, 2)
                row["bytes"] = photo.stat().st_size
                row["prompt_tokens"] = usage.get("promptTokenCount")
                row["raw"] = text
                row.update(evaluate(text, validator, expected_all[photo.name]))
            except UnavailableError as error:
                row.update(status="unavailable", errors=[str(error)[:200]])
            except Exception as error:  # record and continue: one bad call must not stop the run
                row.update(status="error", errors=[str(error)[:200]])
            row.setdefault("latency_s", round(time.perf_counter() - started, 2))
            rows.append(row)
            detail = f"recall={row['recall']} quality={row['photo_quality']}" if row["status"] == "valid" else row["errors"][0][:70]
            print(f"[{run}/{args.runs}] {photo.name:<12} {row['latency_s']:>6}s  {row['status']:<13} {detail}", flush=True)

    RESULTS_DIR.mkdir(exist_ok=True)
    stamp = time.strftime("%Y%m%d-%H%M%S")
    base = RESULTS_DIR / f"{stamp}-{args.mode}"
    base.with_suffix(".json").write_text(json.dumps(rows, ensure_ascii=False, indent=2), encoding="utf-8")
    summary = summarize(rows, expected_all, args, args.prompt)
    base.with_suffix(".md").write_text(summary, encoding="utf-8")
    print("\n" + summary)
    print(f"Resultados em {base.relative_to(ROOT)}.json / .md")
    return 0


if __name__ == "__main__":
    sys.exit(main())
