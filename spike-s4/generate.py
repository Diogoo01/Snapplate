"""Spike S4 (#7), step 1: generate recipes with Gemini and look up TheMealDB.

For each ingredient list:
  - Gemini (gemini-3.5-flash-lite and gemini-3.8-flash) creates one recipe as JSON
    (recipe.schema.json), using only the list plus salt, pepper and water;
  - TheMealDB (free test key "1", single-ingredient filter) returns meals for the main
    ingredient; we keep the meal whose ingredients best match the list.

Usage: spike-s4/.venv/Scripts/python spike-s4/generate.py
Needs GEMINI_API_KEY in .env (repo root). Writes spike-s4/results/generated.json.
"""
import json
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
HERE = Path(__file__).resolve().parent
STAPLES = ["sal", "pimenta", "água"]
MODELS = ["gemini-3.5-flash-lite", "gemini-3.8-flash"]

# Real lists built from the eval photos (fridge + pantry of the same house).
LISTS = {
    "L1": ["carne picada", "tomate", "esparguete", "azeite", "molho de tomate"],
    "L2": ["ovo", "fiambre", "queijo", "leite", "farinha", "manteiga"],
    "L3": ["grão-de-bico", "cuscuz", "polpa de tomate", "azeite", "limão", "vinho branco"],
    "L4": ["arroz", "bacon", "natas de soja", "queijo", "azeitona"],
    "L5": ["aveia", "leite", "kefir", "laranja", "romã", "dióspiro"],
}
# TheMealDB ingredient used for the free single-ingredient filter, and English names of each list
# item to measure how well a meal matches the list (staples ignored).
MEALDB = {
    "L1": ("Minced Beef", ["beef", "tomato", "spaghetti", "olive oil", "tomato sauce", "passata", "chopped tomatoes"]),
    "L2": ("Eggs", ["egg", "ham", "cheese", "milk", "flour", "butter", "cheddar", "parmesan"]),
    "L3": ("Chickpeas", ["chickpea", "couscous", "tomato", "olive oil", "lemon", "white wine", "passata"]),
    "L4": ("Rice", ["rice", "bacon", "cream", "cheese", "olive", "parmesan"]),
    "L5": ("Oats", ["oat", "milk", "kefir", "yogurt", "orange", "pomegranate", "persimmon"]),
}
MEALDB_STAPLES = ["salt", "pepper", "water", "black pepper"]

PROMPT = """És um assistente de cozinha. Cria UMA receita caseira, simples e saborosa, usando apenas estes ingredientes que o utilizador tem em casa:
{items}
Também podes usar sal, pimenta e água. Não uses mais nenhum ingrediente (nem alho, cebola, especiarias ou ervas): se faltar algo, adapta a receita.
Não tens de usar todos os ingredientes; usa os que fizerem sentido juntos.
Para cada ingrediente indica o peso cru em gramas para a receita toda (líquidos: 1 ml = 1 g) e usa o nome exatamente como está na lista.
Indica o número de doses, o tempo total em minutos, os passos e a tua estimativa de calorias por dose.
Responde em português de Portugal."""


def env_key() -> str:
    for line in (ROOT / ".env").read_text(encoding="utf-8").splitlines():
        if line.startswith("GEMINI_API_KEY="):
            return line.split("=", 1)[1].strip().strip('"')
    raise SystemExit("GEMINI_API_KEY not found in .env")


def get_json(url: str) -> dict:
    with urllib.request.urlopen(url, timeout=30) as response:
        return json.load(response)


def gemini(model: str, key: str, prompt: str, schema: dict) -> tuple[dict | None, float, str]:
    body = json.dumps({
        "contents": [{"parts": [{"text": prompt}]}],
        "generationConfig": {"responseMimeType": "application/json", "responseJsonSchema": schema, "temperature": 0.7},
    }).encode()
    url = f"https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent"
    for attempt in range(4):
        started = time.time()
        request = urllib.request.Request(url, data=body, method="POST",
                                         headers={"Content-Type": "application/json", "x-goog-api-key": key})
        try:
            with urllib.request.urlopen(request, timeout=240) as response:
                data = json.load(response)
            text = data["candidates"][0]["content"]["parts"][0]["text"]
            return json.loads(text), time.time() - started, ""
        except urllib.error.HTTPError as error:
            if error.code in (429, 503) and attempt < 3:
                time.sleep(20 * (attempt + 1))  # backoff: model busy or per-minute quota
                continue
            return None, time.time() - started, f"HTTP {error.code}"
        except (TimeoutError, urllib.error.URLError) as error:
            if attempt < 3:
                continue
            return None, time.time() - started, f"timeout/network: {error}"
    return None, 0.0, "gave up"


def mealdb_best(list_id: str) -> dict:
    main, wanted = MEALDB[list_id]
    meals = get_json("https://www.themealdb.com/api/json/v1/1/filter.php?i=" + urllib.parse.quote(main.replace(" ", "_")))
    best = None
    for meal in (meals.get("meals") or [])[:15]:
        full = get_json(f"https://www.themealdb.com/api/json/v1/1/lookup.php?i={meal['idMeal']}")["meals"][0]
        items = [(full[f"strIngredient{i}"] or "").strip() for i in range(1, 21)]
        measures = [(full[f"strMeasure{i}"] or "").strip() for i in range(1, 21)]
        pairs = [(item, measure) for item, measure in zip(items, measures) if item]
        needed = [item for item, _ in pairs if item.lower() not in MEALDB_STAPLES]
        have = [item for item in needed if any(w in item.lower() for w in wanted)]
        coverage = len(have) / len(needed) if needed else 0
        if best is None or coverage > best["coverage"]:
            best = {"meal": full["strMeal"], "id": full["idMeal"], "coverage": round(coverage, 2),
                    "ingredients": pairs, "missing": [i for i in needed if i not in have]}
    best["candidates"] = len(meals.get("meals") or [])
    return best


def main() -> None:
    key = env_key()
    schema = json.loads((HERE / "recipe.schema.json").read_text(encoding="utf-8"))
    results = {}
    for list_id, items in LISTS.items():
        entry = {"list": items, "gemini": {}, "mealdb": None}
        prompt = PROMPT.format(items="\n".join(f"- {item}" for item in items))
        for model in MODELS:
            recipe, seconds, err = gemini(model, key, prompt, schema)
            entry["gemini"][model] = {"recipe": recipe, "seconds": round(seconds, 1), "error": err}
            print(list_id, model, f"{seconds:.1f}s", err or recipe["name"])
            time.sleep(13)  # gemini-3.8-flash free tier: 5 requests/min
        entry["mealdb"] = mealdb_best(list_id)
        print(list_id, "TheMealDB", entry["mealdb"]["meal"], entry["mealdb"]["coverage"])
        results[list_id] = entry
    out = HERE / "results" / "generated.json"
    out.parent.mkdir(exist_ok=True)
    out.write_text(json.dumps(results, ensure_ascii=False, indent=2), encoding="utf-8")
    print("->", out)


if __name__ == "__main__":
    main()
