# .claude

Configuração partilhada do Claude Code para este projeto.

| Peça | Para que serve | Quando se usa |
|---|---|---|
| [`skills/adr/`](skills/adr/SKILL.md) | Skill `/adr`: regista uma decisão já tomada e verifica o índice | Depois de escolheres entre opções |
| [`skills/task/`](skills/task/SKILL.md) | Skill `/task`: issue, board, branch, PR e merge com aprovação | Ao combinar algo para depois, e no início e no fim de cada task |
| [`agents/flutter-reviewer.md`](agents/flutter-reviewer.md) | Subagente que revê código Dart sem o poder alterar | Antes de abrir um PR com código da app |

Uma **skill** é um conjunto de instruções que o Claude segue na própria
conversa. Um **subagente** trabalha à parte, sem ver a conversa: por isso serve
para rever, já que não defende o código que escreveu.

Para verificar as decisões à mão: `python .claude/skills/adr/check.py`.

Avaliação: [spike S9](../docs/spikes/009-claude-skills-agents.md).
