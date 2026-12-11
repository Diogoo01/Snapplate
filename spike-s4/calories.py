"""Spike S4 (#7), step 2: calories per serving for the generated recipes.

Compares, for each Gemini recipe, four numbers (kcal per serving):
  - reference: grams x INSA kcal/100 g with a hand-picked INSA food per ingredient (MANUAL);
  - gemini:    the model's own estimate (kcalPerServing);
  - naive:     automatic match = best INSA name by word overlap (no LLM);
  - llm-match: Gemini picks the INSA food among the top word-overlap candidates.

Usage: spike-s4/.venv/Scripts/python spike-s4/calories.py
Needs spike-s4/data/insa_tca.xlsx (git-ignored, see the spike doc) and results/generated.json.
"""
import json
import re
import sys
import time
import unicodedata
import urllib.error
import urllib.request
from pathlib import Path

import openpyxl

sys.path.insert(0, str(Path(__file__).resolve().parent))
from generate import STAPLES, env_key  # noqa: E402

HERE = Path(__file__).resolve().parent
MATCH_MODEL = "gemini-3.5-flash-lite"

# Hand-picked INSA foods (raw, as bought), reviewed in the spike doc. Gaps noted there.
MANUAL = {
    "carne picada": 198,      # Vaca para cozer ou estufar meio gorda crua (no minced beef in INSA)
    "tomate": 615,            # Tomate cru
    "esparguete": 417,        # Esparguete cru
    "azeite": 395,            # Azeite
    "molho de tomate": 932,   # Molho de tomate
    "ovo": 83,                # Ovo de galinha inteiro, cru
    "fiambre": 1231,          # Fiambre de porco
    "queijo": 50800032,       # Queijo flamengo
    "leite": 25,              # Leite meio gordo, UHT
    "farinha": 415,           # Farinha de trigo tipo 55
    "manteiga": 385,          # Manteiga com sal
    "grão-de-bico": 536,      # Grão-de-bico, demolhado, cozido (jar from the pantry)
    "cuscuz": 2122000006,     # Bulgur (no couscous in INSA)
    "polpa de tomate": 616,   # Tomate em conserva ao natural
    "limão": 661,             # Limão
    "vinho branco": 712,      # Vinho maduro branco, <12,5 % vol.
    "arroz": 402,             # Arroz agulha cru
    "bacon": 311,             # Bacon
    "natas de soja": 250026,  # Creme vegetal de soja para culinária (alternativa à nata)
    "azeitona": 703,          # Azeitona
    "aveia": 444,             # Flocos de aveia
    "kefir": 250005,          # Kefir, natural, líquido
    "laranja": 658,           # Laranja
    "romã": 696,              # Romã
    "dióspiro": 649,          # Dióspiro
}

MATCH_PROMPT = """Para cada ingrediente de uma receita, escolhe o alimento da Tabela da Composição de Alimentos (INSA) que melhor o representa, no estado em que se compra (cru, não cozinhado, salvo se o ingrediente já for cozinhado ou de conserva).
Escolhe só entre os candidatos dados (pelo código). Se nenhum servir, devolve code 0.
{items}"""

MATCH_SCHEMA = {
    "type": "object",
    "properties": {"matches": {"type": "array", "items": {
        "type": "object",
        "properties": {"name": {"type": "string"}, "code": {"type": "integer"}},
        "required": ["name", "code"], "additionalProperties": False}}},
    "required": ["matches"], "additionalProperties": False,
}


def norm(text: str) -> str:
    return "".join(c for c in unicodedata.normalize("NFD", text.lower()) if unicodedata.category(c) != "Mn")


def load_insa() -> dict[int, tuple[str, float]]:
    workbook = openpyxl.load_workbook(HERE / "data" / "insa_tca.xlsx", read_only=True, data_only=True)
    foods = {}
    for row in workbook.worksheets[0].iter_rows(min_row=3, values_only=True):
        if row[0] and row[5] is not None:
            foods[int(row[0])] = (str(row[1]).strip(), float(row[5]))
    return foods


def candidates(name: str, foods: dict, limit: int = 12) -> list[int]:
    words = [w.rstrip("s") for w in re.findall(r"[a-z]+", norm(name)) if len(w) >= 3 and w not in ("de", "com")]
    scored = []
    for code, (food, _) in foods.items():
        food_n = norm(food)
        score = sum(2 if food_n.startswith(w) else 1 for w in words if w in food_n)
        if score:
            score += 0.5 if re.search(r"\bcru", food_n) else 0  # prefer raw foods
            score -= len(food_n) / 1000  # prefer short, generic names
            scored.append((score, code))
    return [code for _, code in sorted(scored, reverse=True)[:limit]]


def llm_match(key: str, ingredients: list[str], foods: dict) -> dict[str, int]:
    blocks = []
    for name in ingredients:
        cands = candidates(name, foods)
        lines = "\n".join(f"  {code}: {foods[code][0]}" for code in cands) or "  (sem candidatos)"
        blocks.append(f"Ingrediente: {name}\n{lines}")
    body = json.dumps({
        "contents": [{"parts": [{"text": MATCH_PROMPT.format(items="\n\n".join(blocks))}]}],
        "generationConfig": {"responseMimeType": "application/json", "responseJsonSchema": MATCH_SCHEMA, "temperature": 0},
    }).encode()
    url = f"https://generativelanguage.googleapis.com/v1beta/models/{MATCH_MODEL}:generateContent"
    for attempt in range(4):
        request = urllib.request.Request(url, data=body, method="POST",
                                         headers={"Content-Type": "application/json", "x-goog-api-key": key})
        try:
            with urllib.request.urlopen(request, timeout=120) as response:
                data = json.load(response)
            matches = json.loads(data["candidates"][0]["content"]["parts"][0]["text"])["matches"]
            return {m["name"]: m["code"] for m in matches}
        except (urllib.error.HTTPError, TimeoutError, urllib.error.URLError):
            time.sleep(20 * (attempt + 1))
    return {}


def per_serving(recipe: dict, codes: dict[str, int | None], foods: dict) -> tuple[float | None, list[str]]:
    total, unknown = 0.0, []
    for item in recipe["ingredients"]:
        name = item["name"].strip().lower()
        if name in STAPLES:
            continue
        code = codes.get(name)
        if not code or code not in foods:
            unknown.append(name)
            continue
        total += item["grams"] * foods[code][1] / 100
    return (round(total / recipe["servings"]) if not unknown else None), unknown


def pct(value, reference):
    return None if value is None or not reference else round(100 * (value - reference) / reference)


def main() -> None:
    key = env_key()
    foods = load_insa()
    generated = json.loads((HERE / "results" / "generated.json").read_text(encoding="utf-8"))
    rows = []
    for list_id, entry in generated.items():
        allowed = set(entry["list"]) | set(STAPLES)
        for model, result in entry["gemini"].items():
            recipe = result["recipe"]
            if not recipe:
                rows.append({"list": list_id, "model": model, "error": result["error"]})
                continue
            names = [i["name"].strip().lower() for i in recipe["ingredients"]]
            invented = [n for n in names if n not in allowed]
            used = [n for n in names if n not in STAPLES]
            reference, ref_unknown = per_serving(recipe, MANUAL, foods)
            naive_codes = {n: (candidates(n, foods)[:1] or [None])[0] for n in used}
            naive, _ = per_serving(recipe, naive_codes, foods)
            llm_codes = llm_match(key, used, foods)
            llm, llm_unknown = per_serving(recipe, {k.strip().lower(): v for k, v in llm_codes.items()}, foods)
            time.sleep(5)
            rows.append({
                "list": list_id, "model": model, "recipe": recipe["name"], "servings": recipe["servings"],
                "minutes": recipe["timeMinutes"], "invented": invented,
                "grams_per_serving": {i["name"]: round(i["grams"] / recipe["servings"]) for i in recipe["ingredients"]},
                "kcal": {"reference": reference, "gemini": round(recipe["kcalPerServing"]), "naive": naive, "llm_match": llm},
                "diff_pct": {"gemini": pct(recipe["kcalPerServing"], reference), "naive": pct(naive, reference),
                             "llm_match": pct(llm, reference)},
                "matches": {n: {"manual": foods.get(MANUAL.get(n), ("?",))[0],
                                "naive": foods.get(naive_codes.get(n), ("?",))[0],
                                "llm": foods.get(llm_codes.get(n), ("?",))[0]} for n in used},
                "unknown": {"reference": ref_unknown, "llm_match": llm_unknown},
            })
            r = rows[-1]
            print(f"{list_id} {model:22} ref={reference} gemini={r['kcal']['gemini']} ({r['diff_pct']['gemini']}%) "
                  f"naive={naive} ({r['diff_pct']['naive']}%) llm={llm} ({r['diff_pct']['llm_match']}%) invented={invented}")
    out = HERE / "results" / "calories.json"
    out.write_text(json.dumps(rows, ensure_ascii=False, indent=2), encoding="utf-8")
    print("->", out)


if __name__ == "__main__":
    main()
