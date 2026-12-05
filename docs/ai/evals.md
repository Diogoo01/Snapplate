# Avaliação da LLM (evals)

Como medimos se a identificação de ingredientes é boa o suficiente, de forma
repetível. Decisão: [ADR-011](../decisions.md#adr-011--avaliação-da-llm-script-próprio-em-evals).

## Como funciona
- **Conjunto de teste:** fotos em `evals/photos/` (**ignorada pelo git**,
  repositório público) e anotações em [`evals/expected.json`](../../evals/expected.json):
  ingredientes esperados (com sinónimos aceites) e a qualidade esperada da
  foto (`good` ou `poor`). Conteúdo de recipientes opacos não é anotado.
- **Prompt e schema avaliados:** `evals/prompts/*.txt` e [`evals/schema.json`](../../evals/schema.json).
- **Script:** [`evals/run.py`](../../evals/run.py) corre cada foto **3 vezes**
  (a mesma foto dá respostas diferentes de chamada para chamada) e calcula:
  - **acerto (recall):** % dos ingredientes esperados encontrados; também só
    nas fotos com vários itens, que são as difíceis;
  - **extras:** itens devolvidos que não correspondem a nenhum esperado
    (revistos à mão: alguns existem e passam para as anotações);
  - **respostas válidas** no schema;
  - **qualidade da foto:** fotos más detetadas e falsos alarmes;
  - **latência** mediana.
- **Resultados:** `evals/results/` (fora do git), em JSON e num resumo
  Markdown. Os resumos relevantes são copiados para o histórico abaixo.

## Quando correr
Sempre que muda o prompt, o schema ou o modelo. Uma corrida completa com 12
fotos são 36 pedidos (dos 500 diários do plano gratuito), ~5 min.

```powershell
python -m venv evals/.venv
evals/.venv/Scripts/python -m pip install -r evals/requirements.txt
evals/.venv/Scripts/python evals/run.py
```

Opções: `--mode prompt` (formato só no texto), `--runs N`, `--prompt <ficheiro>`,
`--photos foto-01.jpg ...` e `--rescore <resultado.json>` (recalcula com as
anotações atuais, sem chamar a API).

## Histórico

### 2026-12-05 — base (prompt v3, `gemini-3.5-flash-lite`, 12 fotos × 3)
| | Schema na API (ADR-010) | Só prompt |
|---|---|---|
| Respostas válidas | **36/36** | 35/36 (`"frasco"` fora da lista de unidades) |
| Acerto médio | 79 % (por corrida: 79 / 80 / 78 %) | 83 % (82 / 85 / 82 %) |
| Acerto nas fotos com vários itens | **65 %** | 70 % |
| Extras por resposta | 0,6 | 0,5 |
| Fotos más detetadas | 0/3 | 0/3 |
| Latência mediana | 4,2 s | 6,0 s |

Conclusões:
- **A descida com o schema é real, mas pequena (~5 pontos).** Repetiu-se em
  duas experiências independentes (S3: 72 → 64 %; aqui: 70 → 65 % nas fotos
  com vários itens) e a variação entre corridas é de só ~2 pontos. Mantém-se o
  schema (ADR-010): formato garantido vale mais do que 5 pontos que o
  utilizador recupera na revisão.
- **Fotos de um só produto: 100 %**, incluindo contraluz, rótulo meio escondido
  e uma foto tremida. As vacas de loiça decorativas nunca foram listadas.
- **As fotos difíceis são as de prateleiras cheias:** a vista geral do
  frigorífico (foto 06) fica em ~50 %; embalagens fechadas (natas de soja,
  grão-de-bico, cuscuz, lasanha) falham quase sempre.
- **`photoQuality` não funciona como está:** nunca devolveu `poor`. Mas o
  modelo leu bem a foto tremida, por isso "foto má" talvez deva significar
  "não consigo identificar" e não "foto desfocada". A rever antes de usar o
  campo na app.
- **Os números agregados dependem do conjunto:** as 5 fotos novas de um só
  produto subiram a média de ~65 % para ~79 %. Comparar sempre versões com o
  mesmo conjunto de fotos e olhar para a linha "fotos com vários itens".

## Privacidade
As fotos ficam só no computador local. No repositório ficam apenas as
anotações (`expected.json`), sem imagens.
