# spike-s4 — receitas e calorias

Scripts descartáveis do spike S4 ([#7](https://github.com/Diogoo01/Snapplate/issues/7)).
Conclusões em [docs/spikes/004-recipes-and-calories.md](../docs/spikes/004-recipes-and-calories.md).
Não são mantidos.

- `generate.py`: receitas do Gemini (2 modelos) e do TheMealDB para 5 listas.
- `calories.py`: calorias por dose com a tabela do INSA (referência manual,
  correspondência ingénua e escolha pelo Gemini) vs estimativa do Gemini.

Para correr (precisa de `GEMINI_API_KEY` no `.env` da raiz):
```powershell
python -m venv spike-s4/.venv
spike-s4/.venv/Scripts/python -m pip install openpyxl==3.1.5
spike-s4/.venv/Scripts/python spike-s4/generate.py
spike-s4/.venv/Scripts/python spike-s4/calories.py
```
A tabela do INSA (`insa_tca.xlsx`) descarrega-se do
[portal PortFIR](https://portfir.insa.min-saude.pt/pt/) para `spike-s4/data/`,
que está fora do git: não a pôr no repositório público. Resultados em
`spike-s4/results/` (também fora do git).

Fonte: Base de Dados da Composição de Alimentos. Instituto Nacional de Saúde
Doutor Ricardo Jorge, I. P.- INSA. v 7.1 - 2026.
