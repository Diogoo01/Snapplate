# Prompts da LLM

Prompts versionados usados pela app. Cada alteração relevante a um prompt
deve ser acompanhada de uma nova execução das avaliações ([evals.md](evals.md)).

Versões de cada prompt, da mais recente para a mais antiga.

### generate-recipe — v1 (spike S4)
- **Objetivo:** uma receita com os ingredientes confirmados (mais sal,
  pimenta e água), com gramas em cru para o cálculo de calorias.
- **Modelo:** `gemini-3.5-flash-lite` ([ADR-014](../decisions.md#adr-014--receitas-geradas-pelo-gemini-35-flash-lite)), temperatura 0,7.
- **Entrada:** lista de ingredientes (texto).
- **Formato de saída (schema):** [`spike-s4/recipe.schema.json`](../../spike-s4/recipe.schema.json).
- **Texto do prompt:** `PROMPT` em [`spike-s4/generate.py`](../../spike-s4/generate.py).
- **Resultado:** 0 ingredientes inventados em 5 receitas; estimativa de kcal
  com erro até 26 %, por isso as calorias vêm do INSA ([ADR-015](../decisions.md#adr-015--calorias-tabela-do-insa--estimativa-do-gemini-como-recurso)).
  Ainda não está nas avaliações de `evals/`.

### match-insa-foods — v1 (spike S4)
- **Objetivo:** escolher, para cada ingrediente, o alimento do INSA entre
  candidatos (por palavras em comum).
- **Modelo:** `gemini-3.5-flash-lite`, temperatura 0.
- **Texto do prompt:** `MATCH_PROMPT` em [`spike-s4/calories.py`](../../spike-s4/calories.py).
- **Resultado:** ±6 % da referência quando encontra todos os alimentos;
  falha nas lacunas da tabela (carne picada, cuscuz).

### identify-ingredients — v3 (spike S3)
- **Objetivo:** como a v2, mais quantidade estimada e qualidade da foto.
- **Modelo:** `gemini-3.5-flash-lite`, temperatura 0.
- **Entrada:** uma foto (JPEG).
- **Formato de saída (schema):** [`spike-s3/schema.json`](../../spike-s3/schema.json), enviado em `responseJsonSchema` ([ADR-010](../decisions.md#adr-010--formato-da-resposta-json-schema-na-api--validação-na-app)).
- **Texto do prompt:** [`evals/prompts/identify-ingredients-v3.txt`](../../evals/prompts/identify-ingredients-v3.txt).
- **Resultado das avaliações:** 36/36 válidas; acerto 79 % (65 % nas fotos com vários itens); fotos más não detetadas ([evals.md](evals.md#histórico)).
- **Alterações face à v2:** regras para `quantity` (número + unidade de uma lista fixa) e para `photoQuality`; schema na API.

### identify-ingredients — v2 (spike S1)
- **Objetivo:** listar os alimentos e bebidas numa foto de frigorífico/despensa.
- **Modelo:** `gemini-3.5-flash-lite` ([ADR-009](../decisions.md#adr-009--modelo-de-visão-gemini-35-flash-lite-via-gemini-api)), temperatura 0.
- **Entrada:** uma foto (JPEG).
- **Formato de saída:** `{"ingredients": [{"name": string, "confidence": 0..1}]}`
  (pedido no texto + `responseMimeType: application/json`; schema formal no S3).
- **Texto do prompt:** `PROMPTS["v2"]` em [`spike-s1/run.py`](../../spike-s1/run.py).
- **Resultado das avaliações:** 71 % de acerto em 7 fotos, ~2,5 s
  ([spike 001](../spikes/001-gemini-vision.md)).
- **Alterações face à v1:** percorrer a foto por zonas, ler rótulos de
  embalagens fechadas, ignorar o que não se come, não adivinhar recipientes
  opacos, nome genérico em vez de marca (v1: 64 %).

## Modelo de entrada
```markdown
### <nome-do-prompt> — vN
- **Objetivo:**
- **Modelo:**
- **Entrada:**
- **Formato de saída (schema):**
- **Texto do prompt:**
- **Resultado das avaliações:**
- **Alterações face à versão anterior:**
```
