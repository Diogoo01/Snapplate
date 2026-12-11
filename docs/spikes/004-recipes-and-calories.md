# Spike 004 — Receitas geradas e cálculo de calorias

- **Issue:** #7
- **Estado:** Concluído
- **Data de início / fim:** 2026-12-07 / 2026-12-11
- **Limite de tempo:** 4 h

## Pergunta
As receitas geradas pela LLM são coerentes e as calorias calculadas com uma
base nutricional são plausíveis?

## Critério de sucesso
- [x] 5 receitas geradas a partir de listas de ingredientes reais, sem
  ingredientes inventados → 10 receitas (5 listas × 2 modelos), 0 inventados
- [x] Calorias por dose dentro de ±20 % de um cálculo manual de referência
  → sim com o `gemini-3.8-flash` (5/5) e com o INSA + escolha pelo Gemini
  (6/6 quando encontra todos os alimentos); não com o `gemini-3.5-flash-lite`
  (3/5)
- [x] Comparação: estimativa da LLM vs cálculo com uma base nutricional
  (INSA) e receitas da LLM vs API de receitas (TheMealDB)

## Abordagem
Escolhas do utilizador: comparar receitas geradas pelo Gemini com uma API de
receitas (TheMealDB) e calcular as calorias com a tabela do INSA.

1. **5 listas reais**, montadas a partir das fotos das avaliações
   (frigorífico + despensa da mesma casa). Sal, pimenta e água contam como
   sempre disponíveis.

   | # | Ingredientes |
   |---|---|
   | L1 | carne picada, tomate, esparguete, azeite, molho de tomate |
   | L2 | ovo, fiambre, queijo, leite, farinha, manteiga |
   | L3 | grão-de-bico, cuscuz, polpa de tomate, azeite, limão, vinho branco |
   | L4 | arroz, bacon, natas de soja, queijo, azeitona |
   | L5 | aveia, leite, kefir, laranja, romã, dióspiro |
2. **Receitas do Gemini** ([`spike-s4/generate.py`](../../spike-s4/generate.py)):
   uma receita por lista com o `gemini-3.5-flash-lite` (ADR-009) e outra com
   o `gemini-3.8-flash`, em JSON com schema
   ([`recipe.schema.json`](../../spike-s4/recipe.schema.json)): ingredientes
   com gramas em cru, doses, tempo, passos e estimativa de kcal por dose.
   Temperatura 0,7 (variedade).
3. **TheMealDB** (chave de teste "1"): filtro gratuito por um ingrediente
   principal; fica a receita cujos ingredientes mais coincidem com a lista.
4. **Calorias** ([`spike-s4/calories.py`](../../spike-s4/calories.py)),
   kcal por dose com as gramas da receita:
   - **referência:** alimento do INSA escolhido à mão para cada ingrediente
     (em cru, como se compra);
   - **Gemini:** a estimativa do próprio modelo;
   - **ingénuo:** o alimento do INSA com mais palavras em comum com o nome;
   - **INSA + Gemini:** o Gemini escolhe entre os 12 candidatos com mais
     palavras em comum.

## Bases nutricionais consideradas (2026-12-07)
| | USDA FoodData Central | INSA — Tabela da Composição de Alimentos | Ciqual (ANSES) |
|---|---|---|---|
| Origem | EUA | Portugal | França |
| Nomes | Inglês | **Português** | Francês/inglês |
| Acesso | API grátis (chave api.data.gov, 1000 pedidos/h) ou ficheiros para descarregar | Excel grátis no portal PortFIR (versão 7.1, 2026) | Ficheiros em open data |
| Licença | Domínio público (CC0), segundo fontes secundárias | Uso permitido **com indicação visível da fonte**; site com "todos os direitos reservados" (ver abaixo) | Open data; licença exata por confirmar |
| Alimentos portugueses | Fraca | **Forte** | Média |

Excluída: Open Food Facts. É útil para produtos com código de barras, mas
fraca para ingredientes genéricos ("cebola", "arroz").

Fontes: [FoodData Central API Guide](https://fdc.nal.usda.gov/api-guide),
[PortFIR / INSA](https://portfir.insa.min-saude.pt/pt/),
[Ciqual (ANSES)](https://www.anses.fr/en/content/anses-ciqual-food-composition-table).

## Resultados

### Receitas: Gemini vs TheMealDB
| Lista | `gemini-3.5-flash-lite` | `gemini-3.8-flash` | TheMealDB (cobertura da lista) |
|---|---|---|---|
| L1 | Esparguete com carne picada e tomate | Esparguete com carne picada e molho de tomate | Minced Beef Pie (30 %: faltam cebola, cogumelos, massa quebrada…) |
| L2 | Panquecas salgadas de fiambre e queijo | Crepes recheados com fiambre e queijo | Pão de queijo (67 %: falta tapioca) |
| L3 | Cuscuz com grão-de-bico e tomate | Estufado de grão-de-bico com vinho branco e cuscuz de limão | Hummus (40 %: faltam tahini, alho, iogurte) |
| L4 | Arroz cremoso com bacon e queijo | Arroz cremoso de bacon e queijo com azeitonas | Arroz com feijão jamaicano (22 %) |
| L5 | Papa de aveia e kefir com fruta | Papas de aveia com dióspiro e romã | Almôndegas dinamarquesas (22 %, sem relação) |

- **Gemini: 0 ingredientes inventados em 10 receitas.** Os passos são
  coerentes, as doses plausíveis (75–80 g de massa, 50–67 g de arroz e
  100 g de carne por dose) e os tempos realistas (10–30 min).
- Um deslize: a papa de aveia do `flash-lite` usa romã nos passos mas não a
  põe na lista de ingredientes (fica sem gramas nem calorias). A validação
  na app tem de comparar passos e ingredientes.
- **TheMealDB não serve:** nenhuma receita se faz só com o que há em casa
  (cobertura de 22–67 %); está em inglês, com medidas como "1 cup"; a
  procura grátis só aceita um ingrediente; publicar a app exige chave paga.
- **Latência:** `flash-lite` 1,4–5,7 s; `gemini-3.8-flash` **92–206 s**
  (raciocina antes de responder), lento demais para a app.

### Calorias por dose (kcal)
| Receita | Referência | Gemini | Ingénuo | INSA + Gemini |
|---|---|---|---|---|
| L1 flash-lite | 615 | 550 (−11 %) | 480 (−22 %) | — (carne picada) |
| L1 3.8-flash | 624 | 580 (−7 %) | 489 (−22 %) | — (carne picada) |
| L2 flash-lite | 418 | 310 (**−26 %**) | 439 (+5 %) | 428 (+2 %) |
| L2 3.8-flash | 548 | 573 (+5 %) | 575 (+5 %) | 563 (+3 %) |
| L3 flash-lite | 524 | 420 (−20 %) | — (cuscuz) | — (cuscuz) |
| L3 3.8-flash | 536 | 550 (+3 %) | — (cuscuz) | — (cuscuz) |
| L4 flash-lite | 437 | 520 (+19 %) | 553 (**+27 %**) | — (queijo) |
| L4 3.8-flash | 574 | 565 (−2 %) | 689 (+20 %) | 581 (+1 %) |
| L5 flash-lite | 329 | 310 (−6 %) | 386 (+17 %) | 340 (+3 %) |
| L5 3.8-flash | 303 | 317 (+5 %) | 364 (+20 %) | 322 (+6 %) |

- **Estimativa do `gemini-3.8-flash`:** 5/5 dentro de ±7 %.
- **Estimativa do `flash-lite`:** 3/5 dentro de ±20 % (−26 % nas panquecas).
- **INSA + Gemini:** quando encontra todos os alimentos, fica dentro de
  ±6 % (6/6). Falha em 4/10 receitas:
  - **lacunas da tabela:** não há "carne picada" nem "cuscuz" (a referência
    usou "vaca para estufar meio gorda crua" e "bulgur");
  - uma vez devolveu "nenhum serve" para "queijo", que noutra receita
    resolveu bem.
- **Ingénuo (só palavras em comum):** escolhe mal (leite de cabra, ovo de
  codorniz, queijo Brie, bolacha de aveia).
- **O estado do ingrediente pesa muito:** para "grão-de-bico", o Gemini
  escolheu "seco, cru" (327 kcal/100 g) em vez de cozido de frasco
  (119 kcal/100 g). A diferença não afetou as contas acima porque o cálculo
  parou no cuscuz, mas numa receita completa seria um erro grande. A app
  tem de saber se o ingrediente é seco, cozido ou de conserva.
- **Limite do teste:** a referência usa as gramas da própria receita. Mede o
  cálculo, não se as porções servidas são realistas. A referência foi
  escolhida à mão por mim (Claude) e não por uma nutricionista.

## Limites e condições do plano gratuito
- **Gemini:** as receitas são pedidos de texto, com a mesma quota da
  identificação. `gemini-3.5-flash-lite`: 15 pedidos/min, 500/dia;
  `gemini-3.8-flash`: 5/min, **20/dia**. Uma receita com escolha de
  alimentos no INSA gasta 2 pedidos.
- **INSA (v 7.1, 2026):** Excel gratuito (407 KB, ~1376 alimentos, kcal por
  100 g de parte comestível). A folha "Informação adicional" diz que, ao
  descarregar, se aceitam as condições de uso e que tem de constar **de
  forma visível** a fonte: "Fonte: Base de Dados da Composição de
  Alimentos. Instituto Nacional de Saúde Doutor Ricardo Jorge, I. P.-
  INSA. v 7.1 - 2026". O site diz "todos os direitos reservados". Para
  incluir a tabela na app, confirmar por email com o INSA
  (tabela.alimentos@insa.min-saude.pt). O ficheiro não vai para o
  repositório (`spike-s4/data/`, fora do git).
- **TheMealDB:** a chave de teste "1" serve só para desenvolvimento e uso
  educativo. **Publicar na loja exige chave paga**, e a procura por vários
  ingredientes também. Sem limite de pedidos publicado.

## Conclusão
**Sim, com condições.** As receitas geradas pelo Gemini são coerentes e
usam só o que há em casa (0 ingredientes inventados em 10). As calorias
calculadas com o INSA ficam a ±6 % da referência quando todos os alimentos
são encontrados. A estimativa direta do `flash-lite` não chega (falhou os
±20 % em 2 de 5 receitas).

Decisões do utilizador:
- **Receitas (D13):** geradas pelo `gemini-3.5-flash-lite`, o modelo que já
  usamos. O `gemini-3.8-flash` estima melhor as calorias, mas demora
  minutos e só tem 20 pedidos/dia. O TheMealDB foi rejeitado.
- **Calorias (D14):** cálculo com o INSA, com o Gemini a escolher o alimento
  entre candidatos. Quando falta algum alimento, mostra-se a estimativa do
  Gemini, marcada como aproximada.

Trabalho que fica para a implementação:
- **Tabela de sinónimos** para as lacunas do INSA (ex.: carne picada →
  vaca meio gorda crua; cuscuz → bulgur ou sêmola), mantida no repositório.
- **Estado do ingrediente:** a receita deve dizer se o grão-de-bico, o
  feijão, etc. são secos ou cozidos (de frasco), para escolher o alimento
  certo.
- **Validação da receita:** os ingredientes dos passos têm de estar na lista
  de ingredientes (falhou uma vez: romã).
- **INSA:** pedir confirmação ao INSA antes de publicar e mostrar a fonte
  na app ("Fonte: Base de Dados da Composição de Alimentos. INSA. v 7.1 -
  2026").
- **Avaliações:** acrescentar receitas e calorias ao `evals/` (estas 5
  listas como base), para medir mudanças de prompt.

Decisões resultantes: [ADR-014](../decisions.md#adr-014--receitas-geradas-pelo-gemini-35-flash-lite) (D13) e
[ADR-015](../decisions.md#adr-015--calorias-tabela-do-insa--estimativa-do-gemini-como-recurso) (D14).
