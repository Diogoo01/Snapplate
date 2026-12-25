# Spike 009 — Skills e subagentes do Claude Code

- **Issue:** #11
- **Estado:** Concluído
- **Data de início / fim:** 2026-12-25 / 2026-12-25
- **Limite de tempo:** 2 h

## Pergunta
Que skills e subagentes do Claude Code trazem valor real a este projeto?

## Critério de sucesso
- [x] 1 skill e 1 subagente criados em `.claude/`
- [x] Usados numa task real e avaliados
- [x] Ponytail testado numa task real, com e sem, e decidido se fica (só as
      regras; o plugin não foi instalado)

## Abordagem
1. Criar a skill `/adr` e um verificador do registo de decisões.
2. Criar o subagente `flutter-reviewer`, só de leitura.
3. Usá-los no trabalho já feito (#31 e #33).
4. Comparar a mesma task com e sem as regras do Ponytail.

## Resultados

### Skill `/adr`
O verificador (`check.py`) encontrou duas falhas reais no primeiro uso: as
ADR-020 e 021 não estavam no índice. A skill completa registou depois a ADR-022.

### Subagente `flutter-reviewer`
Reviu o código da #31 (2200 linhas de diff) em 1 min 43 s, com cerca de 119 mil
tokens (Sonnet). Encontrou 7 problemas: 3 médios e 4 menores, nenhum grave.
Todos passavam no `flutter analyze` e nos 26 testes. Os 3 médios foram
verificados:

| Problema | Verificação |
|---|---|
| Barra do Android tapa parte do botão "Remover" | Código do Flutter |
| Ícones claros na barra do Android, no tema claro | Código do Flutter |
| Rodar o telemóvel faz perder a posição da página | Teste: 180 px → 0 |

Nesta primeira revisão, as instruções foram dadas a um agente genérico, porque o
subagente só ficou disponível alguns minutos depois de ser criado.

Segundo uso, já pelo nome, nas correções da #35: 1 min 3 s e cerca de 68 mil
tokens. Encontrou um erro que as correções introduziram (uma lista nova de
receitas saltava para a posição da antiga ao rodar), confirmado com um teste que
falhava. A verificação no emulador encontrou outro que a leitura do código não
apanhou: a revisão não substitui ver a app a correr.

### Skill `/task`
Criada durante o spike, a pedido do utilizador (candidata desde o
[spike S10](010-github-issues.md)). No primeiro uso, o script do board corrigiu
duas issues (#33 e #35) que estavam sem label e fora do board. As fases de PR e
merge ainda não foram usadas do início ao fim.

### Ponytail
Repositório confirmado: `DietrichGebert/ponytail`, versão 5.4.0, licença MIT.
**O plugin não foi instalado.** Testaram-se só as regras de escrita de código
dele (`skills/ponytail/SKILL.md`, commit `c018488`), porque o plugin corre
programas em cada sessão e em cada mensagem e guarda um registo local de uso.

Task: corrigir os 7 problemas da revisão (#35). Dois agentes receberam o mesmo
pedido, com o mesmo modelo, em cópias separadas do projeto.

| | Sem regras | Com regras | Diferença |
|---|---|---|---|
| Linhas acrescentadas em `lib/` | 51 | 45 | −12% |
| Linhas acrescentadas em `test/` | 287 | 229 | −20% |
| Testes (eram 26) | 41 | 36 | −5 |
| Tempo | 10 min 33 s | 6 min 44 s | −36% |
| Tokens indicados pelo Claude Code | 131 mil | 131 mil | igual |

- As duas versões cumprem os critérios da #35, e os testes da versão sem regras
  também passam no código da versão com regras.
- As correções são quase iguais. A diferença principal é um widget auxiliar que
  a versão com regras não criou.
- **Limites:** foi uma só execução de cada, numa task pequena e já bem descrita.
  A versão sem regras fez mais verificações dos próprios testes, o que explica
  parte do tempo. O custo em dinheiro não foi medido. Isto não confirma nem
  desmente os números anunciados pelo projeto (−53% de código).

### Outros agentes considerados
| Agente | Decisão |
|---|---|
| Planeamento, exploração, segurança | Já vêm com o Claude Code (`Plan`, `Explore`, `/security-review`) |
| Testes | Não criar: quem escreve o código escreve os testes, e o CI corre-os |
| Avaliação da LLM | Rever quando mudar o prompt ou o modelo; os scripts estão em `evals/` |

## Limites e condições do plano gratuito
Skills e subagentes não têm custo próprio, mas gastam o limite de uso do Claude.

## Conclusão
Trazem valor: `/adr`, `/task` e `flutter-reviewer`. O revisor compensa em cada
PR com código da app, não em cada pequena alteração.

O plugin Ponytail não é instalado, mas três ideias dele passam a regras do
projeto. Decisão: [ADR-022](../decisions.md#adr-022--ferramentas-do-claude-code-e-revisão-do-código).
