# Visão do produto

## Problema
Olhar para o frigorífico e não saber o que cozinhar leva a desperdício de
comida e a decisões pouco saudáveis.

## Proposta
Tirar uma foto ao frigorífico ou à despensa e receber ideias de refeições
feitas com o que já existe, ajustadas ao tempo disponível e aos objetivos do
utilizador, com as calorias por dose.

## Princípios
- **Sem desperdício:** priorizar o que já existe em casa.
- **Sem contas:** sem registo nem login no MVP.
- **Custo zero:** só serviços com plano gratuito.

## MVP
1. **Foto** — tirar ou escolher uma ou mais fotos, que se juntam na mesma
   lista ([ADR-026](decisions.md#adr-026--várias-fotos-na-mesma-lista)). Antes de tirar a foto, a app mostra
   um aviso curto sobre como tirar uma boa foto aos ingredientes (boa luz,
   porta aberta, ingredientes visíveis e não tapados).
2. **Revisão de ingredientes** — a app identifica os ingredientes e o
   utilizador corrige (adicionar, remover, editar).
   - Itens identificados com pouca confiança são destacados para o
     utilizador confirmar ou corrigir.
   - Se a foto não permitir identificar bem os ingredientes, a app pede
     para tirar outra.
   - A app não adivinha o que não se vê (ex.: conteúdo de recipientes
     opacos): ignora esses itens ou pergunta ao utilizador.
3. **Receitas** — sugestões adequadas ao tempo e aos objetivos, com calorias
   por dose.

## Fora do MVP
- Diário de refeições
- Favoritos
- Leitura de código de barras
- Sincronização na cloud

## Objetivos pessoais do projeto
- Explorar e testar ferramentas atuais da indústria.
- Aprender a criar agentes e skills e aplicá-los neste projeto.
- Evoluir na área de IA.
- Aprender Flutter ([ADR-016](decisions.md#adr-016--app-em-flutter-em-vez-de-kotlin-nativo)).
