---
name: adr
description: Regista uma decisão já tomada pelo utilizador em docs/decisions.md, no formato ADR do projeto, e atualiza o índice e as decisões por tomar. Usar sempre que o utilizador escolhe entre opções técnicas ou de produto, ou pede para registar uma decisão.
argument-hint: "[decisão tomada]"
allowed-tools: Read, Edit, Grep, Bash(python .claude/skills/adr/check.py)
---

# Registar uma decisão (ADR)

Decisão: $ARGUMENTS

## Antes de escrever
- O utilizador tem de já ter escolhido. Se ainda não escolheu, não escrevas:
  apresenta 2–3 opções com prós e contras, recomenda uma e espera.
- Usa só opções e motivos que apareceram na conversa, num spike ou na issue.
  Se faltar um motivo, pergunta; não o inventes.

## Passos
1. Lê a secção "Modelo", o índice e "Decisões por tomar" em
   `docs/decisions.md`, e a última ADR como exemplo do tom.
2. Acrescenta a ADR no fim do ficheiro, com o número seguinte, a data de hoje e
   a issue. Em "Consequências", inclui o que fica pior ou por fazer.
3. Acrescenta a linha no **índice**.
4. Se a decisão estava em "Decisões por tomar", remove-a de lá.
5. Se substitui outra ADR, muda o estado da antiga para
   `Substituída por ADR-NNN` na ADR e no índice. Não apagues a antiga.
6. Procura com Grep outros documentos que a decisão torne errados
   (`CLAUDE.md`, `docs/architecture.md`, `docs/conventions.md`,
   `docs/roadmap.md`) e corrige só essas frases.
7. Corre `python .claude/skills/adr/check.py` e corrige o que ele apontar.

Escreve em PT-PT, com frases curtas. Não faças commit.
