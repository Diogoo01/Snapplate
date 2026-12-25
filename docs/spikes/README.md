# Spikes

Cada spike tem uma issue no GitHub e um ficheiro `NNN-nome.md` criado a partir
do [template](_template.md).

| # | Issue | Pergunta | Limite | Estado |
|---|---|---|---|---|
| S1 | [#4](https://github.com/Diogoo01/Snapplate/issues/4) | O Gemini (plano gratuito) identifica ingredientes numa foto real do frigorífico? | 4 h | [Concluído](001-gemini-vision.md) |
| S2 | [#8](https://github.com/Diogoo01/Snapplate/issues/8) | Um modelo alternativo (Groq/OpenRouter ou no dispositivo) é melhor ou igual e gratuito? | 3 h | [Concluído](002-llm-alternatives.md) |
| S3 | [#5](https://github.com/Diogoo01/Snapplate/issues/5) | O structured output devolve JSON válido de forma consistente? | 2 h | [Concluído](003-structured-output.md) |
| S4 | [#7](https://github.com/Diogoo01/Snapplate/issues/7) | As receitas geradas são coerentes e as calorias calculadas são plausíveis? | 4 h | [Concluído](004-recipes-and-calories.md) |
| S5 | [#6](https://github.com/Diogoo01/Snapplate/issues/6) | O Firebase AI Logic com App Check protege a chave sem backend? | 3 h | [Concluído](005-firebase-ai-logic.md) |
| S6 | [#9](https://github.com/Diogoo01/Snapplate/issues/9) | Que forma de captura (plugins de Flutter) e que tamanho/compressão de imagem? | 2 h | [Concluído](006-image-capture.md) |
| S7 | [#3](https://github.com/Diogoo01/Snapplate/issues/3) | Quanto custa (tempo) um CI Android no GitHub Actions? | 2 h | [Concluído](007-github-actions-ci.md) |
| S8 | [#10](https://github.com/Diogoo01/Snapplate/issues/10) | Screenshot tests (golden tests do Flutter) correm bem no CI? | 2 h | [Falta decidir](008-golden-tests.md) |
| S9 | [#11](https://github.com/Diogoo01/Snapplate/issues/11) | Que skills/subagentes do Claude Code são úteis neste projeto? | 2 h | [Concluído](009-claude-skills-agents.md) |
| S10 | [#1](https://github.com/Diogoo01/Snapplate/issues/1) | O fluxo GitHub Issues + Projects funciona para nós? | 1 h | [Concluído](010-github-issues.md) |
| S11 | [#19](https://github.com/Diogoo01/Snapplate/issues/19) | O Maestro permite testes E2E simples da app, localmente e no CI, sem custos? | 2 h | Por iniciar (Fase 2) |
| S12 | [#22](https://github.com/Diogoo01/Snapplate/issues/22) | Que backend próprio, gratuito, guarda a chave do Gemini e só aceita pedidos da app? | 4 h | [Concluído](012-backend.md) |
| S13 | [#26](https://github.com/Diogoo01/Snapplate/issues/26) | Uma app Flutter envia fotos ao nosso Worker com App Check? | 3 h | [Concluído](013-flutter-app-check.md) |

Os critérios de sucesso detalhados estão em cada issue. Ordem sugerida:
S10 → S7 → S1 → S3 → S5 → S12 → S4 → S2 → S13 → S6 → S8 (S9 em paralelo).
