# Convenções

## Idioma
| O quê | Idioma |
|---|---|
| Documentação, issues, PRs | Português (PT-PT) |
| Código (classes, funções, variáveis, comentários no código) | Inglês |
| Mensagens de commit | Inglês |

## Commits — Conventional Commits
Formato: `tipo(âmbito opcional): descrição no imperativo`

| Tipo | Uso |
|---|---|
| `feat` | Nova funcionalidade |
| `fix` | Correção de bug |
| `docs` | Só documentação |
| `test` | Testes |
| `refactor` | Alteração sem mudar comportamento |
| `build` | Flutter, Gradle, dependências |
| `ci` | GitHub Actions |
| `chore` | Manutenção geral |
| `spike` | Código exploratório de um spike |

Exemplos: `docs: add ADR for LLM provider`, `feat(scan): add photo picker`.
Referenciar a issue no corpo ou no PR (`Refs #12`, `Closes #12`).

## Branches
`tipo/NN-descricao-curta`, onde `NN` é o número da issue.
Exemplos: `docs/3-project-structure`, `spike/5-gemini-vision`, `feat/12-photo-picker`.

## Antes de escrever código
Regras da [ADR-022](decisions.md#adr-022--ferramentas-do-claude-code-e-revisão-do-código):
1. **Procurar antes de criar.** Usar, por esta ordem: o que já existe na app, o
   que o Flutter e o Dart trazem, uma biblioteca já instalada. Só depois
   escrever algo novo.
2. **Corrigir a causa.** Antes de corrigir um erro, ver todos os sítios que usam
   esse código e corrigir uma vez, no sítio comum.
3. **Marcar os atalhos.** Uma solução simples com um limite conhecido leva um
   comentário: `// Shortcut: <limit>; revisit when <condition>.`

Código fácil de ler vale mais do que código curto.

## Código Dart
Seguir o [Effective Dart](https://dart.dev/effective-dart) e formatar com
`dart format`. Lint com `flutter_lints`
([ADR-019](decisions.md#adr-019--rede-testes-lint-e-atualizações-da-app)).

Nomes pelo papel da classe ([ADR-018](decisions.md#adr-018--arquitetura-mvvm-com-provider-num-só-projeto)): `XScreen`, `XViewModel`,
`XRepository`, `XService`. Uma pasta por funcionalidade em `lib/`.
