# Registo de decisões (ADR)

Cada decisão importante fica registada aqui. Uma decisão não se apaga: se
mudar, cria-se uma nova ADR que a **substitui** e a antiga passa a
`Substituída por ADR-NNN`.

**Estados:** `Proposta` · `Aceite` · `Rejeitada` · `Substituída`

## Índice
| ADR | Título | Estado | Data |
|---|---|---|---|
| [001](#adr-001--gestão-de-tasks-no-github-issues--projects) | Gestão de tasks no GitHub Issues + Projects | Aceite | 2026-11-24 |
| [002](#adr-002--estratégia-de-branches-github-flow) | Estratégia de branches: GitHub Flow | Aceite | 2026-11-24 |
| [003](#adr-003--repositório-público) | Repositório público | Aceite | 2026-11-24 |
| [004](#adr-004--sem-licença-por-agora) | Sem licença (por agora) | Aceite | 2026-11-24 |
| [005](#adr-005--fins-de-linha-lf-em-todo-o-repositório) | Fins de linha LF em todo o repositório | Aceite | 2026-11-24 |
| [006](#adr-006--ambiente-de-desenvolvimento-android-studio--claude-code) | Ambiente de desenvolvimento: Android Studio + Claude Code | Aceite | 2026-11-24 |
| [007](#adr-007--política-de-merge-o-claude-faz-merge-após-aprovação-explícita) | Política de merge: o Claude faz merge após aprovação explícita | Aceite | 2026-11-24 |
| [008](#adr-008--ci-um-único-job-gradle-no-github-actions) | CI: um único job Gradle no GitHub Actions | Aceite | 2026-11-24 |
| [009](#adr-009--modelo-de-visão-gemini-35-flash-lite-via-gemini-api) | Modelo de visão: Gemini 3.5 Flash-Lite via Gemini API | Aceite | 2026-11-25 |
| [010](#adr-010--formato-da-resposta-json-schema-na-api--validação-na-app) | Formato da resposta: JSON Schema na API + validação na app | Aceite | 2026-11-27 |
| [011](#adr-011--avaliação-da-llm-script-próprio-em-evals) | Avaliação da LLM: script próprio em `evals/` | Aceite | 2026-12-05 |
| [012](#adr-012--proteção-da-chave-backend-próprio) | Proteção da chave: backend próprio | Aceite | 2026-12-07 |
| [013](#adr-013--backend-cloudflare-workers--typescript) | Backend: Cloudflare Workers + TypeScript | Aceite | 2026-12-07 |
| [014](#adr-014--receitas-geradas-pelo-gemini-35-flash-lite) | Receitas geradas pelo Gemini 3.5 Flash-Lite | Aceite | 2026-12-11 |
| [015](#adr-015--calorias-tabela-do-insa--estimativa-do-gemini-como-recurso) | Calorias: tabela do INSA + estimativa do Gemini como recurso | Aceite | 2026-12-11 |
| [016](#adr-016--app-em-flutter-em-vez-de-kotlin-nativo) | App em Flutter, em vez de Kotlin nativo | Aceite | 2026-12-22 |
| [017](#adr-017--captura-com-image_picker-foto-a-1024-px-q85) | Captura com `image_picker`, foto a 1024 px (q85) | Aceite | 2026-12-22 |
| [018](#adr-018--arquitetura-mvvm-com-provider-num-só-projeto) | Arquitetura: MVVM com Provider, num só projeto | Aceite | 2026-12-25 |
| [019](#adr-019--rede-testes-lint-e-atualizações-da-app) | Rede, testes, lint e atualizações da app | Aceite | 2026-12-25 |
| [020](#adr-020--estética-da-app) | Estética da app | Aceite | 2026-12-25 |
| [021](#adr-021--logo-da-app) | Logo da app | Aceite | 2026-12-25 |
| [022](#adr-022--ferramentas-do-claude-code-e-revisão-do-código) | Ferramentas do Claude Code e revisão do código | Aceite | 2026-12-25 |
| [023](#adr-023--ilha-de-navegação-só-com-ícones) | Ilha de navegação só com ícones | Aceite | 2026-12-25 |
| [024](#adr-024--dados-do-perfil-com-shared_preferences) | Dados do Perfil com `shared_preferences` | Aceite | 2026-12-25 |
| [025](#adr-025--versão-da-app-em-cada-entrega) | Versão da app em cada entrega | Aceite | 2026-12-25 |
| [026](#adr-026--várias-fotos-na-mesma-lista) | Várias fotos na mesma lista | Aceite | 2026-12-25 |

## Decisões por tomar
| ID | Decisão | Depende de |
|---|---|---|
| D-CONTAS | Login e dados na nuvem: Firebase ou Supabase | Spike (#48) |
| D17 | Testes de UI | S8 |
| D-DIAG | Ferramenta de diagramas | — |

---

## Modelo

```markdown
## ADR-NNN — Título
- **Estado:** Proposta | Aceite | Rejeitada | Substituída por ADR-NNN
- **Data:** AAAA-MM-DD
- **Spike relacionado:** docs/spikes/NNN-nome.md (se existir)

### Contexto
Que problema ou necessidade obriga a decidir.

### Opções consideradas
1. **Opção A** — prós / contras
2. **Opção B** — prós / contras

### Decisão
Opção escolhida e porquê.

### Consequências
O que muda, o que fica mais fácil, que custos ou riscos aceitamos.
```

---

## ADR-001 — Gestão de tasks no GitHub Issues + Projects
- **Estado:** Aceite
- **Data:** 2026-11-24
- **Spike relacionado:** S10 (familiarização com GitHub Issues e Projects)

### Contexto
O trabalho é dividido em tasks pequenas com critério de aceitação e feito
task a task. É preciso um sítio para as guardar e acompanhar.

### Opções consideradas
1. **GitHub Issues + Projects** — padrão da indústria; liga issues a PRs
   (`Closes #N`); templates; board kanban; acessível ao Claude Code via `gh`.
   Contra: fora do repositório, precisa de rede.
2. **TASKS.md no repositório** — simples, versionado, offline. Contra: não
   liga a PRs, difícil de gerir à medida que cresce.
3. **Ambos** — TASKS.md como índice. Contra: duplicação e risco de dessincronizar.

### Decisão
**GitHub Issues + Projects.** O utilizador já conhece o equivalente no GitLab;
um spike curto (S10) valida o fluxo no GitHub.

### Consequências
- Templates de issue em `.github/ISSUE_TEMPLATE/` (task, spike, bug).
- O Claude Code precisa do GitHub CLI (`gh`) instalado e autenticado.
- Spikes têm uma issue **e** um ficheiro em `docs/spikes/` com a conclusão.

---

## ADR-002 — Estratégia de branches: GitHub Flow
- **Estado:** Aceite
- **Data:** 2026-11-24

### Contexto
Queremos que o CI valide o trabalho antes de integrar.

### Opções consideradas
1. **GitHub Flow** — `main` sempre estável; branches curtas por task; merge
   via PR com CI verde. Contra: um pouco mais de cerimónia a solo.
2. **Trunk-based com commits diretos na `main`** — mais rápido. Contra: o CI
   só corre depois de integrar, contrariando o objetivo.

### Decisão
**GitHub Flow.**

### Consequências
- Uma branch e um PR por task; nome `tipo/NN-descricao` (ver
  [conventions.md](conventions.md)).
- Proteção da `main` (PR obrigatório + checks do CI) a configurar quando o CI existir.

---

## ADR-003 — Repositório público
- **Estado:** Aceite
- **Data:** 2026-11-24

### Contexto
O GitHub Actions tem minutos limitados em repositórios privados e as builds
Android são pesadas. O projeto é de aprendizagem.

### Opções consideradas
1. **Público** — minutos de CI ilimitados; secret scanning, push protection e
   CodeQL grátis; serve de portefólio. Contra: código e histórico visíveis;
   risco de expor segredos.
2. **Privado** — código fechado. Contra: limite mensal de minutos; passar a
   público mais tarde expõe todo o histórico.

### Decisão
**Público desde o início**, com mitigações ativas antes do primeiro push.

### Consequências
- `.gitignore` exclui `local.properties`, keystores, `.env`, `google-services.json`
  (até decisão do S5) e `evals/photos/`.
- Segredos do CI só em GitHub Secrets.
- Secret scanning e push protection ativos no repositório.
- Fotos pessoais nunca vão para o repositório.
- A licença é tratada na ADR-004.

---

## ADR-004 — Sem licença (por agora)
- **Estado:** Aceite
- **Data:** 2026-11-24

### Contexto
O repositório é público (ADR-003). Sem ficheiro `LICENSE`, o código fica com
todos os direitos reservados: pode ser visto, mas não copiado nem reutilizado.

### Opções consideradas
1. **Sem licença** — opção por omissão; o autor mantém todos os direitos.
   Contra: ninguém pode reutilizar o código legalmente.
2. **MIT** — permissiva e a mais comum; só exige manter a atribuição.
   Contra: qualquer pessoa pode reutilizar, incluindo comercialmente.
3. **Apache-2.0** — como a MIT, com cláusula explícita de patentes.
   Contra: mais longa; pouco relevante para um projeto pessoal.

### Decisão
**Sem licença por agora.** Pode ser revista a qualquer momento acrescentando
um ficheiro `LICENSE` (nova ADR que substitui esta).

### Consequências
- Não se cria ficheiro `LICENSE`; o repositório é criado sem licença.

---

## ADR-005 — Fins de linha LF em todo o repositório
- **Estado:** Aceite
- **Data:** 2026-11-24
- **Issue:** #2

### Contexto
O desenvolvimento é feito em Windows (CRLF) e o CI corre em Linux (LF). Scripts
como o `gradlew` falham com CRLF, e o git mostra avisos LF/CRLF a cada commit.

### Opções consideradas
1. **Tudo em LF** (`* text=auto eol=lf`, exceto `.bat`/`.cmd` em CRLF) — disco,
   repositório e CI iguais; acaba com os avisos. Contra: programas Windows muito
   antigos podem mostrar mal ficheiros LF.
2. **Nativo por sistema** (`* text=auto` + exceções para scripts) — CRLF no
   Windows. Contra: disco ≠ repositório; avisos continuam; cada script novo
   precisa de exceção.
3. **Mínima** (só `gradlew` em LF + binários) — simples. Contra: não resolve os
   avisos nem garante consistência.

### Decisão
**Tudo em LF** (opção 1), via `.gitattributes`.

### Consequências
- O `.gitattributes` na raiz define as regras, incluindo ficheiros binários.
- Ficheiros novos ficam em LF no disco, mesmo em Windows.

---

## ADR-006 — Ambiente de desenvolvimento: Android Studio + Claude Code
- **Estado:** Aceite
- **Data:** 2026-11-24
- **Issue:** #13

### Contexto
É preciso escolher onde se escreve, corre e depura a app, e que assistentes de
IA se usam, sem custos e sem duplicar ferramentas.

### Opções consideradas
1. **Android Studio + Claude Code** — IDE oficial para Android (emulador,
   previews do Compose, debugger, Gradle); um único agente de IA; o Claude Code
   tem extensão para IDEs JetBrains. Contra: dois programas abertos.
2. **Opção 1 + Gemini in Android Studio** — autocomplete e ajuda contextual
   gratuitos. Contra: dois assistentes de IA.
3. **Cursor para editar + Android Studio para correr** — ferramenta popular.
   Contra: dois editores e dois agentes; suporte fraco a Kotlin/Android;
   limites do plano gratuito.

### Decisão
**Android Studio + Claude Code.**

### Consequências
- O Android Studio é o IDE para correr, depurar e ver previews.
- O Claude Code é o único agente de IA que altera código no projeto.
- Revisitável se surgir interesse em comparar outras ferramentas (via spike).
- **Nota (2026-12-22):** com o Flutter ([ADR-016](#adr-016--app-em-flutter-em-vez-de-kotlin-nativo)),
  usa-se o plugin de Flutter no Android Studio; a UI também se vê no browser.

---

## ADR-007 — Política de merge: o Claude faz merge após aprovação explícita
- **Estado:** Aceite
- **Data:** 2026-11-24
- **Issue:** #13

### Contexto
Com o GitHub Flow (ADR-002), cada task termina num PR. A trabalhar a solo, o
GitHub não permite que o autor aprove o próprio PR, por isso uma regra de
"aprovação obrigatória" na `main` não é utilizável.

### Opções consideradas
1. **O utilizador faz sempre o merge** no GitHub — controlo total. Contra:
   trabalho manual repetido.
2. **O Claude faz o merge após aprovação explícita do utilizador em cada PR**
   — o utilizador continua a rever e a decidir; o merge é automático.
   Contra: a revisão do diff continua a ser necessária (e desejável).
3. **Auto-merge do GitHub** quando o CI passa — padrão em equipas com CI forte.
   Contra: sem CI ainda não tem efeito; o CI passa a ser a única barreira.

### Decisão
**Opção 2 agora.** Quando existir CI forte (depois do spike S7, #3), rever para
a opção 3 ou uma combinação (CI verde obrigatório + aprovação em chat).

### Consequências
- O Claude só corre `gh pr merge --squash --delete-branch` depois de o
  utilizador escrever explicitamente que aprova **aquele** PR. Uma aprovação
  não vale para outros PRs.
- Merge sempre em *squash*; a branch é apagada.
- Quando o CI existir, a proteção da `main` exige os checks verdes.

---

## ADR-008 — CI: um único job Gradle no GitHub Actions
- **Estado:** Aceite
- **Data:** 2026-11-24
- **Spike relacionado:** [docs/spikes/007-github-actions-ci.md](spikes/007-github-actions-ci.md) (#3)

### Contexto
O spike S7 mostrou que um CI Android (build + testes unitários + lint) demora
~1 min 20 s com cache e é gratuito num repositório público. Falta decidir a
forma do workflow definitivo (decisão D19).

### Opções consideradas
1. **Um job, uma invocação do Gradle**
   (`./gradlew assembleDebug testDebugUnitTest lintDebug`) — mais simples e
   mais rápido no total (uma configuração e um restauro de cache). Contra:
   um só check no PR; é preciso ver o log para saber que passo falhou.
2. **Três jobs paralelos** (build, testes, lint) — checks separados no PR.
   Contra: cada job restaura ~600 MB de cache e configura o Gradle; mais
   lento no total para um projeto pequeno; mais complexo.

### Decisão
**Um único job** (opção 1). Rever para jobs paralelos se o build ficar lento.

### Consequências
- O workflow corre em `pull_request` **e** em `push` na `main` (só a `main`
  grava a cache do Gradle; os PRs reutilizam-na em modo só de leitura).
- JDK igual ao `toolchainVersion` de `gradle/gradle-daemon-jvm.properties`.
- `gradlew` com permissão de execução no git.
- A proteção da `main` passa a exigir este check verde.
- O workflow é criado na Fase 2, com o projeto Android definitivo; nessa altura
  revê-se a ADR-007 (auto-merge).
- **Nota (2026-12-22):** com o Flutter ([ADR-016](#adr-016--app-em-flutter-em-vez-de-kotlin-nativo)),
  mantém-se o job único, mas os comandos e os tempos são a rever na Fase 2.

---

## ADR-009 — Modelo de visão: Gemini 3.5 Flash-Lite via Gemini API
- **Estado:** Aceite
- **Data:** 2026-11-25
- **Spike relacionado:** [docs/spikes/001-gemini-vision.md](spikes/001-gemini-vision.md)
  (#4) e [002-llm-alternatives.md](spikes/002-llm-alternatives.md) (#8)

### Contexto
A app precisa de um modelo de visão gratuito que identifique os ingredientes
numa foto (decisão D11). Os spikes S1 e S2 compararam quatro modelos com 7
fotos reais e duas versões do prompt.

### Opções consideradas
1. **`gemini-3.5-flash-lite` via Gemini API** — melhor acerto (71 %), ~2 s por
   foto, poucas invenções; no EEE as fotos não são usadas para melhorar os
   produtos. Contra: 503 ocasionais no plano gratuito; os termos exigem o
   plano pago para disponibilizar a app a utilizadores no EEE.
2. **`nvidia/nemotron-3.5-super-vl:free` via OpenRouter** — sempre disponível
   no teste; acerto parecido (68 %). Contra: 25–40 s por foto; inventa mais
   (21 extras com o prompt v2); 50–1000 pedidos/dia; o OpenRouter diz que os
   modelos gratuitos não são para produção.
3. **Modelos maiores (`gemini-3.8-flash`, `gemma-4-31b-it:free`)** — Contra:
   quase sempre indisponíveis (503/429) no plano gratuito.

### Decisão
**`gemini-3.5-flash-lite` via Gemini API** (opção 1), com o prompt v2 como
ponto de partida.

### Consequências
- O acerto (~71 %) fica abaixo do objetivo de 80 %: o passo de revisão do
  utilizador é essencial e tem de ser rápido (destacar pouca confiança,
  adicionar o que falta).
- O fornecedor de LLM fica isolado atrás de uma interface na app, para se
  poder trocar de modelo (ex.: OpenRouter) sem mexer no resto.
- A app trata 503/429 com novas tentativas com espera e uma mensagem clara.
- A proteção da chave depende do S5 (Firebase AI Logic / D12).
- Os limites gratuitos são por projeto e partilhados por todos os
  utilizadores: **15 pedidos/min e 500 pedidos/dia** (1 foto = 1 pedido).
  Suficiente para desenvolvimento e testers; a rever antes de publicar.
- **Risco aceite:** antes de publicar para utilizadores no EEE é preciso rever
  a restrição dos termos (plano pago, outro fornecedor ou distribuição
  limitada). Para desenvolvimento e aprendizagem, o plano gratuito serve.
- O prompt continua a ser melhorado no S3, medido com o mesmo script.

---

## ADR-010 — Formato da resposta: JSON Schema na API + validação na app
- **Estado:** Aceite
- **Data:** 2026-11-27
- **Spike relacionado:** [docs/spikes/003-structured-output.md](spikes/003-structured-output.md) (#5)

### Contexto
A app tem de ler automaticamente a resposta do modelo de visão (decisão D15).
Uma resposta fora do formato faz a app falhar. O spike S3 comparou 50
chamadas só com o formato descrito no prompt com 50 chamadas com o JSON
Schema enviado na API.

### Opções consideradas
1. **JSON Schema na API (`responseJsonSchema`) + validação na app** — 0
   respostas inválidas em 50. Contra: acerto mais baixo no teste (64 % vs
   72 %), possivelmente em parte variação.
2. **Só prompt + validação + nova tentativa quando falha** — acerto um pouco
   mais alto no teste. Contra: 6 % de respostas inválidas; cada falha gasta
   mais um pedido dos 500 diários e mais espera.

### Decisão
**JSON Schema na API + validação na app** (opção 1).

### Consequências
- A resposta segue o schema de [`spike-s3/schema.json`](../spike-s3/schema.json):
  `photoQuality` (`good`/`poor` + motivo) e `ingredients[]` com `name`,
  `quantity` (`amount` + `unit` de uma lista fixa) e `confidence`.
- Na revisão, a unidade é escolhida numa caixa de escolhas com os mesmos
  valores do schema.
- A app valida sempre a resposta, mesmo com schema na API; uma resposta
  inválida é tratada como erro com mensagem ao utilizador.
- A melhoria do acerto passa a ser trabalho de prompt, medido pelas
  avaliações (D21).
- `photoQuality` só é usado na app depois de testado com fotos más.

---

## ADR-011 — Avaliação da LLM: script próprio em `evals/`
- **Estado:** Aceite
- **Data:** 2026-12-05
- **Issue:** #20
- **Spikes relacionados:** [001](spikes/001-gemini-vision.md), [003](spikes/003-structured-output.md)

### Contexto
Cada mudança de prompt, schema ou modelo tem de ser medida da mesma forma
(decisão D21). Os spikes S1 e S3 mostraram que a mesma foto dá resultados
diferentes de chamada para chamada, por isso uma só corrida não chega.

### Opções consideradas
1. **Script próprio em `evals/`** (evolução dos scripts dos spikes) — já
   funciona; uma só dependência (`jsonschema`); percebe-se cada linha.
   Contra: somos nós a manter; sem interface para comparar versões.
2. **Promptfoo** — ferramenta open source muito usada; comparação lado a lado,
   cache, relatórios e CI. Contra: mais uma ferramenta (Node.js); a métrica de
   acerto com sinónimos tem de ser escrita à parte; exigia um spike.
3. **Plataforma alojada (Langfuse, Braintrust)** — painéis e histórico.
   Contra: fotos pessoais num serviço externo; conta; excessivo nesta fase.

### Decisão
**Script próprio em `evals/`** (opção 1). O Promptfoo pode ser revisto mais
tarde (nova ADR) se o script ficar difícil de manter.

### Consequências
- Conjunto de teste: 12 fotos (7 de frigorífico/despensa, 5 de um só produto,
  1 delas tremida), cada uma corrida 3 vezes. Fotos fora do git.
- Métricas: acerto (geral e nas fotos com vários itens), extras, respostas
  válidas, deteção de fotos más, latência. Ver [ai/evals.md](ai/evals.md).
- Corre-se à mão sempre que mudam o prompt, o schema ou o modelo; os resumos
  relevantes ficam no histórico de `docs/ai/evals.md`.
- Os scripts dos spikes (`spike-s1/`, `spike-s3/`) ficam como registo e não
  são mantidos.

## ADR-012 — Proteção da chave: backend próprio
- **Estado:** Aceite
- **Data:** 2026-12-07
- **Issue:** #6
- **Spikes relacionados:** [005](spikes/005-firebase-ai-logic.md)

### Contexto
A app chama o Gemini ([ADR-009](#adr-009--modelo-de-visão-gemini-35-flash-lite-via-gemini-api)),
e a chave da API não pode estar no APK: qualquer pessoa a extrai e gasta a
quota do projeto. O repositório é público ([ADR-003](#adr-003--repositório-público)).
O spike S5 mostrou que o Firebase AI Logic com App Check resolve isto sem
servidor e no plano gratuito. O utilizador preferiu, mesmo assim, um backend
próprio.

### Opções consideradas
1. **Firebase AI Logic + App Check** (testado no S5): sem servidor, custo
   zero, a chave nunca está na app. Contra: dependência do Firebase; o Play
   Integrity de produção precisa da Play Console.
2. **Backend próprio** (proxy entre a app e o modelo): a chave fica no
   servidor. Prós: independência do fornecedor de IA (dá para trocar de
   modelo ou de serviço sem atualizar a app); limites, validação e registos
   do lado do servidor; mais aprendizagem (prioridade do projeto). Contra:
   mais trabalho e mais um serviço para manter; o servidor também tem de
   verificar que o pedido vem da app.
3. **Chave na app** (`BuildConfig`): a mais simples, mas a chave fica
   exposta. Rejeitada.

Sobre o `google-services.json` (critério do S5):
1. **Fora do repositório; no CI vem de um GitHub Secret**.
2. Commitar (a documentação do Firebase diz que não é secreto).
3. Commitar um ficheiro falso só para o CI compilar.

### Decisão
- **Backend próprio** (opção 2). A plataforma de alojamento, a linguagem, o
  empacotamento (Docker) e a forma de o servidor verificar que o pedido vem
  da app ficam para um spike novo. Só serviços com plano gratuito.
- **`google-services.json` fora do repositório** (opção 1), caso a app use
  Firebase (ex.: App Check para proteger o backend).

### Consequências
- A app não fala diretamente com o Gemini: chama o nosso backend, que guarda
  a chave (em segredos do alojamento, nunca no repositório).
- Novo spike para o backend; ver a issue criada a partir do S5.
- O backend precisa de proteção contra abuso. Uma hipótese a avaliar no
  spike: a app envia um token do Firebase App Check e o servidor verifica-o
  com o Firebase Admin SDK, juntando o que o S5 provou a um backend nosso.
- O backend acrescenta latência e um ponto de falha; os erros 503 e de quota
  do Gemini continuam a ter de ser tratados (S5).
- O resultado do S5 fica como alternativa documentada: se o backend se
  revelar caro de manter, o AI Logic é o plano B (nova ADR).
- `.gitignore` mantém `google-services.json`; se o CI precisar dele, vem de
  um GitHub Secret em base64.

## ADR-013 — Backend: Cloudflare Workers + TypeScript
- **Estado:** Aceite
- **Data:** 2026-12-07
- **Issue:** #22
- **Spikes relacionados:** [012](spikes/012-backend.md), [005](spikes/005-firebase-ai-logic.md)

### Contexto
O [ADR-012](#adr-012--proteção-da-chave-backend-próprio) decidiu ter um
backend próprio a guardar a chave do Gemini, mas deixou a plataforma, a
linguagem, o Docker e a forma de verificar a app para o spike S12. Só
serviços com plano gratuito utilizável sem pagar.

### Opções consideradas
1. **Cloudflare Workers + TypeScript**: sem cartão, 100 000 pedidos/dia,
   não adormece, arranque em milissegundos. Contra: linguagem nova; limite
   de 10 ms de CPU por pedido; sem Docker.
2. **Render + Kotlin (Ktor) em Docker**: sem cartão, mesma linguagem da app,
   aprende-se Docker. Contra: adormece após 15 min e o pedido seguinte
   espera ~1 min; pode reiniciar a qualquer momento.
3. **Google Cloud Run + Kotlin em Docker**: arranque rápido e quota
   generosa. Contra: exige conta de faturação com cartão.

### Decisão
**Cloudflare Workers + TypeScript** (opção 1). O Worker verifica o token do
Firebase App Check (JWT, chaves públicas da Google) e reencaminha a foto
para o Gemini com o `pipeTo` nativo, sem a ler, para ficar dentro dos 10 ms
de CPU. **Sem Docker.**

### Consequências
- A app envia a foto em base64 no corpo, com `X-Photo-Type` e
  `X-Firebase-AppCheck`; o Worker responde `401` sem token válido e
  `503 model_busy` / `429 quota_exceeded` quando o Gemini não pode
  responder.
- **Risco aceite:** o Worker não valida a foto. Quem tiver um token válido
  do App Check pode alterar o pedido ao Gemini. **Antes de publicar** a app
  testa-se o envio pela Files API do Gemini, que elimina este risco.
- A chave fica em `wrangler secret`; `.dev.vars` (testes locais) fica fora
  do git.
- O prompt e o schema continuam numa só fonte (`evals/`), importados pelo
  Worker.
- A app continua a precisar do Firebase (App Check), por isso mantém-se o
  `google-services.json` fora do git (ADR-012).
- Aprende-se TypeScript e o modelo serverless; o Docker fica fora do
  projeto por agora.

## ADR-014 — Receitas geradas pelo Gemini 3.5 Flash-Lite
- **Estado:** Aceite
- **Data:** 2026-12-11
- **Issue:** #7
- **Spikes relacionados:** [004](spikes/004-recipes-and-calories.md)

### Contexto
Depois de o utilizador confirmar os ingredientes, a app sugere receitas
(decisão D13). As receitas têm de usar o que existe em casa (princípio "sem
desperdício"), estar em português e ter gramas por ingrediente para o
cálculo de calorias.

### Opções consideradas
1. **`gemini-3.5-flash-lite`** (o modelo da identificação, ADR-009):
   1,4–5,7 s, 500 pedidos/dia, 0 ingredientes inventados em 5 receitas.
   Contra: a sua estimativa de calorias falhou os ±20 % em 2 de 5.
2. **`gemini-3.8-flash`**: receitas um pouco mais cuidadas e calorias a ±7 %.
   Contra: 92–206 s por receita e 20 pedidos/dia no plano gratuito.
3. **TheMealDB** (API de receitas): receitas reais. Contra: cobriu só 22–67 %
   dos ingredientes das listas; inglês e medidas imperiais; publicar exige
   chave paga.

### Decisão
**Receitas geradas pelo `gemini-3.5-flash-lite`** (opção 1), em JSON com
schema (ingredientes com gramas em cru, doses, tempo, passos), só com os
ingredientes confirmados mais sal, pimenta e água.

### Consequências
- As calorias não vêm da estimativa do modelo, mas do cálculo da ADR-015.
- A app valida a receita: só ingredientes da lista (ou sal, pimenta, água) e
  os passos não podem referir ingredientes fora da lista de ingredientes.
- Cada receita é 1 pedido ao Gemini (mais 1 para escolher os alimentos do
  INSA), dentro da mesma quota diária da identificação.
- O prompt das receitas passa a ser versionado em `docs/ai/prompts.md` e
  avaliado em `evals/` (ADR-011).
- O `gemini-3.8-flash` pode ser revisto se ficar mais rápido ou com mais
  quota (nova ADR).

## ADR-015 — Calorias: tabela do INSA + estimativa do Gemini como recurso
- **Estado:** Aceite
- **Data:** 2026-12-11
- **Issue:** #7
- **Spikes relacionados:** [004](spikes/004-recipes-and-calories.md)

### Contexto
A app mostra calorias por dose (decisão D14). No S4, a estimativa direta do
`flash-lite` falhou os ±20 % em 2 de 5 receitas, enquanto o cálculo com a
Tabela da Composição de Alimentos do INSA ficou a ±6 % quando encontrou
todos os alimentos.

### Opções consideradas
1. **INSA + estimativa como recurso:** calcular com o INSA (o Gemini escolhe
   o alimento entre candidatos); se faltar algum alimento, mostrar a
   estimativa do Gemini marcada como aproximada.
2. **Só INSA:** valores sempre com fonte oficial. Contra: 4 de 10 receitas
   ficaram sem valor por lacunas da tabela.
3. **Só estimativa do Gemini:** a mais simples. Contra: imprecisa e sem
   fonte verificável.

### Decisão
**Tabela do INSA, com a estimativa do Gemini como recurso** (opção 1).

### Consequências
- kcal por dose = Σ (gramas × kcal/100 g do alimento do INSA) ÷ doses.
- É preciso uma **tabela de sinónimos** para as lacunas do INSA (ex.: carne
  picada, cuscuz) e saber o **estado** do ingrediente (seco, cozido, de
  conserva), que muda muito as calorias.
- Valores calculados e aproximados aparecem de forma diferente na app.
- A app mostra de forma visível a fonte exigida pelo INSA. Antes de
  publicar, pede-se confirmação ao INSA (tabela.alimentos@insa.min-saude.pt);
  o ficheiro Excel não vai para o repositório público.
- Onde fica a tabela (app ou backend) decide-se na arquitetura da app.

## ADR-016 — App em Flutter, em vez de Kotlin nativo
- **Estado:** Aceite
- **Data:** 2026-12-22
- **Issue:** #26
- **Spikes relacionados:** [013](spikes/013-flutter-app-check.md)

### Contexto
O projeto nasceu em Kotlin, sem ADR que o registasse. O utilizador aprendeu
entretanto Flutter e acha-o mais fácil, sobretudo por ver as alterações
aparecerem logo no ecrã e também no browser. Ainda não há código da app, só
apps de teste, por isso mudar agora é barato.

### Opções consideradas
1. **Kotlin nativo + Compose:** via oficial do Android, acesso direto à câmara
   e ao App Check; já usado no spike S5. Contra: maior curva de aprendizagem;
   só Android.
2. **Flutter (Dart):** o utilizador já o começou a aprender; hot reload; a UI
   também corre no browser; possibilidade de iPhone mais tarde. Contra: a
   câmara e o App Check dependem de plugins.

### Decisão
**Flutter** (opção 2). O alvo do produto continua a ser o **Android**; o
browser serve para ver e desenvolver a UI, não é uma plataforma a publicar.

### Consequências
- Não muda nada nas ADR-009 a 015: modelo, prompts, schema, avaliações,
  backend, receitas e calorias não dependem da linguagem da app.
- A D4 (Compose vs Views) deixa de se aplicar.
- **App Check:** o spike S13 confirmou que o plugin para Flutter funciona com
  o Worker (ADR-013), com o debug provider. Falta testar o Play Integrity.
- **Browser:** o Worker só aceita a app Android. No browser, a UI usa dados de
  exemplo, a não ser que se decida o contrário (App Check para web e CORS).
- **CI (ADR-008):** mantém-se um único job, mas os comandos passam a ser do
  Flutter; tempos por medir e nova ADR quando se decidir.
- **Ambiente (ADR-006):** mantém-se o Android Studio, com o plugin de Flutter.
- **S6:** as medições de resolução continuam válidas; a captura compara
  plugins de Flutter. **S8:** o Roborazzi não se aplica; a pergunta passa a
  ser sobre golden tests.
- `spike-s5/` e `spike-ci/` ficam como registo; não são a base da app.

## ADR-017 — Captura com `image_picker`, foto a 1024 px (q85)
- **Estado:** Aceite
- **Data:** 2026-12-22
- **Issue:** #9
- **Spikes relacionados:** [006](spikes/006-image-capture.md)

### Contexto
A app precisa de uma foto da galeria ou da câmara e de a enviar ao backend com
um tamanho razoável (decisão D9).

### Opções consideradas
**Captura**
1. **`image_picker`:** galeria e câmara do sistema, sem permissões, reduz a
   foto. Contra: não permite dicas por cima da imagem da câmara.
2. **`camera` + `image_picker`:** câmara dentro da app, com dicas durante a
   captura. Contra: pede permissão, ~120 linhas nossas, não reduz a foto.

**Tamanho** (acerto nas 12 fotos de avaliação; original: 80,5 %, 412 KB)
1. **1024 px, q85:** 81,0 %, 128 KB.
2. **1536 px, q85:** 81,1 %, 264 KB.
3. **512 px, q85:** 78,4 %, 39 KB.

### Decisão
**`image_picker`**, com a foto reduzida a **1024 px no lado maior, JPEG q85**.

### Consequências
- A app não pede a permissão da câmara. Se um dia se juntar o plugin `camera`,
  passa a pedi-la, mesmo para a câmara do sistema.
- O aviso sobre como tirar uma boa foto aparece antes de abrir a câmara.
- A app chama `retrieveLostData()` ao arrancar, para recuperar a foto se o
  Android a fechar durante a captura.
- Reduzir a foto poupa dados, não quota: são 1430 tokens em qualquer tamanho.
- Se o modelo mudar (ADR-009), repetir a medição com `evals/run.py --photos-dir`.

## ADR-018 — Arquitetura: MVVM com Provider, num só projeto
- **Estado:** Aceite
- **Data:** 2026-12-25
- **Issue:** #29

### Contexto
Antes de criar o projeto Flutter é preciso decidir como se organiza o código:
arquitetura e gestão de estado (D5), modularização (D6) e injeção de
dependências (D7). Decidem-se juntas porque a biblioteca de estado também
liga as peças. O MVP tem poucos ecrãs e o utilizador está a começar em Flutter.

### Opções consideradas
**Base:** a do [guia oficial do Flutter](https://docs.flutter.dev/app-architecture/guide),
com ecrãs, view models, repositórios e serviços. A camada de casos de uso é
opcional no guia e fica de fora.

**Gestão de estado**
1. **Provider + `ChangeNotifier`:** a mais simples; o guia oficial recomenda o
   `provider` para a injeção de dependências, e o `ChangeNotifier` vem com o
   Flutter. Contra: os estados de carregamento e erro escrevem-se à mão.
2. **Riverpod:** trata bem de "a carregar / erro / pronto". Contra: mais
   conceitos; repete pedidos falhados por omissão, o que gasta quota do Gemini.
3. **Bloc:** muito estruturado e fácil de testar. Contra: mais código por
   ação; demasiado para uma app deste tamanho.

### Decisão
**MVVM com Provider + `ChangeNotifier`** (opção 1), num **só projeto** com uma
pasta por funcionalidade. O `provider` faz também a injeção de dependências.

### Consequências
- Os ecrãs não têm lógica; os view models não conhecem widgets nem HTTP.
- Os repositórios recebem os serviços no construtor: nos testes e no browser
  usa-se um serviço com dados de exemplo.
- A repetição em caso de 503 do Gemini fica no repositório.
- Mudar para Riverpod mais tarde afeta sobretudo os view models e a ligação
  das dependências (nova ADR).
- Separar em pacotes só se a app crescer muito (nova ADR).

## ADR-019 — Rede, testes, lint e atualizações da app
- **Estado:** Aceite
- **Data:** 2026-12-25
- **Issue:** #31

### Contexto
Faltavam quatro escolhas pequenas para criar o projeto Flutter: rede e JSON
(D8), testes unitários (D16), lint (D18) e atualização de dependências (D20).

### Opções consideradas
- **D8:** `http` + JSON escrito à mão (simples, já usado no S13; a repetição
  de pedidos é código nosso) · `dio` + `json_serializable` (mais funções, mas
  mais bibliotecas e geração de código para 2 ou 3 pedidos).
- **D16:** `flutter_test` + fakes escritos por nós (sem bibliotecas extra) ·
  `flutter_test` + `mocktail` (cria os objetos falsos, mas prende os testes à
  implementação).
- **D18:** `flutter_lints` (regras da equipa do Flutter) ·
  `very_good_analysis` (muito mais exigente).
- **D20:** Dependabot mensal (incluído no GitHub) · Renovate (exige instalar
  uma app externa) · à mão (fácil de esquecer).

### Decisão
`http` + JSON à mão, `flutter_test` + fakes, `flutter_lints` com `dart format`
e Dependabot mensal com as atualizações agrupadas.

### Consequências
- Os serviços com dados de exemplo servem também de fakes nos testes.
- Os PRs do Dependabot seguem a ADR-007: merge só com aprovação.

## ADR-020 — Estética da app
- **Estado:** Aceite
- **Data:** 2026-12-25
- **Issue:** #31

### Contexto
A app precisava de um aspeto próprio antes dos primeiros ecrãs. O pedido foi
uma app atual, simples e com poucas cores, que funcione também em tema escuro
e com o telemóvel deitado.

### Opções consideradas
- **Fundo:** branco puro (demasiado claro) · creme forte (demasiado amarelo) ·
  branco quente `#F5F2EB`.
- **Cor de destaque:** verde (rejeitado) · laranja `#FC9C65`.
- **Letra:** Figtree (rejeitada) · IBM Plex Sans (licença OFL).
- **Navegação:** barra preta a toda a largura (rejeitada) · barra branca
  flutuante com três botões.

### Decisão
- Fundo `#F5F2EB`, cartões brancos, texto `#282624` e um único destaque
  laranja, sempre com texto escuro por cima.
- Tema escuro com a mesma estrutura, que segue a definição do telemóvel.
- IBM Plex Sans, incluída na app.
- Barra flutuante em baixo (aspeto revisto na ADR-023); com o telemóvel deitado passa para o lado direito
  e os ecrãs ficam com duas colunas.
- Receitas sem fotografias: não temos fotos reais dos pratos.

### Consequências
- As cores estão só em `app/lib/core/app_theme.dart`.
- Os testes percorrem o fluxo em cinco tamanhos de ecrã, com letra normal e a
  200 %, e verificam o contraste do texto (WCAG AA) nos dois temas.
- A letra acrescenta cerca de 0,5 MB à app.

## ADR-021 — Logo da app
- **Estado:** Aceite
- **Data:** 2026-12-25
- **Issue:** #33

### Contexto
A app precisava de um logo próprio, que ligasse foto e comida e se lesse em
tamanho de ícone, com as cores da ADR-020.

### Opções consideradas
- **Ovo estrelado na mira:** a app Fridge AI, concorrente direta, já usa um ovo
  em forma de câmara.
- **Laranja-obturador e variantes com "S":** pareciam uma bola de basquetebol
  ou não lembravam nem câmara nem comida.
- **Câmara com talheres:** próxima da FoodShot AI.
- **Câmara em linha com uma rodela de laranja na lente** e uma folha no lugar
  do botão de disparo.

### Decisão
Câmara em linha, na versão reforçada: traço grosso, seis gomos e folha maior.
Laranja sobre fundo creme, para se distinguir das câmaras brancas sobre laranja
que já existem.

### Consequências
- Todos os ficheiros são gerados por `design/logo/generate.py`; não editar os
  ícones à mão.
- Não encontrámos nenhuma app com este desenho, mas a ideia de juntar câmara e
  citrino existe em ilustrações e modelos à venda.
- Antes de publicar, pesquisar marcas no INPI e no EUIPO.

## ADR-022 — Ferramentas do Claude Code e revisão do código
- **Estado:** Aceite
- **Data:** 2026-12-25
- **Issue:** #11
- **Spike relacionado:** [009-claude-skills-agents.md](spikes/009-claude-skills-agents.md)

### Contexto
Era preciso escolher que skills e subagentes valem a pena. O utilizador não
conta rever código, só se for mesmo necessário: quer uma app funcional e
otimizada. A verificação do código não pode depender dessa leitura.

### Opções consideradas
1. **Instalar o plugin Ponytail** — traz regras, comandos de revisão e um painel
   de custos. Contra: corre programas em cada sessão e mensagem, e os comandos
   repetem o que já temos.
2. **Não usar nada do Ponytail** — mais simples. Contra: perdem-se regras que as
   nossas não tinham.
3. **Trazer só as regras úteis**, escritas por nós. Contra: o teste não mediu
   cada regra em separado.

### Decisão
**Opção 3.** Ficam:
- as skills `/adr` e `/task` e o subagente `flutter-reviewer`;
- três regras em [conventions.md](conventions.md#antes-de-escrever-código):
  procurar antes de criar, corrigir a causa, marcar os atalhos.

O código da app é revisto pelo `flutter-reviewer` antes de cada PR. O utilizador
aprova pelo que muda na app e pelo que ficou por verificar. O merge continua a
precisar da aprovação escrita (ADR-007).

### Consequências
- Cada PR tem de explicar o que muda para quem usa a app, sem obrigar a ler o
  código, e avisar quando for mesmo preciso que o utilizador o leia.
- Ninguém além do Claude lê o código por norma, por isso há erros que podem
  passar. Os testes, o CI e ver a app a correr pesam mais.
- Cada revisão gasta limite de uso do Claude (68 a 119 mil tokens nas duas
  primeiras).

## ADR-023 — Ilha de navegação só com ícones
- **Estado:** Aceite
- **Data:** 2026-12-25
- **Issue:** #40

### Contexto
Ao usar a app num telemóvel real, a ilha da ADR-020 pareceu confusa e a cor no
tema escuro não agradou. Era também preciso lugar para o Perfil.

### Opções consideradas
- **Cor no tema escuro:** azul-noite `#18233F` (rejeitado) · azul-ardósia ·
  creme · grafite quente `#3A3632`.
- **Câmara:** botão à parte ao lado da ilha (rejeitado) · botão flutuante acima
  da ilha (rejeitado) · dentro da ilha num círculo laranja (parecia o ecrã
  selecionado) · dentro da ilha, igual aos outros botões.
- **No mercado:** Vivino, Cal AI e SnapCalorie destacam o botão principal fora da
  linha dos separadores; Instagram e Pinterest usam um **+** simples no topo.
  Onde a barra se vê, a cor desse botão não marca o ecrã atual.
- **Botões:** com nome por baixo · só ícones, como nas apps atuais.

### Decisão
- Quatro ícones à mesma distância: Início, Receitas, câmara e Perfil.
- Grafite quente no tema escuro; branco com sombra suave no claro.
- O ecrã atual tem o ícone preenchido, a laranja, e um ponto por baixo.
- A câmara é um ícone simples com um **+**. O laranja só aparece no ecrã atual.

### Consequências
- Sem nomes à vista, cada ícone tem de ser evidente. O nome continua disponível
  para leitores de ecrã e ao manter o dedo no botão.
- A câmara fica menos evidente nas Receitas e no Perfil. O Início mantém o botão
  grande "Tirar foto".
- O ícone das Receitas é igual vazio e preenchido: só mudam a cor e o ponto.
- No tema claro o ícone ativo usa um laranja mais escuro (`#B8531A`), porque o
  da app não tem contraste suficiente sobre branco.
- Em ecrãs muito pequenos a ilha encolhe ligeiramente para caber.

## ADR-024 — Dados do Perfil com `shared_preferences`
- **Estado:** Aceite
- **Data:** 2026-12-25
- **Issue:** #42

### Contexto
O Perfil guarda poucas coisas: nome, restrições e tema. Têm de se manter ao
fechar a app. Ainda não há login.

### Opções consideradas
1. **`shared_preferences`** — da equipa do Flutter, simples, própria para
   definições. Contra: não serve para listas grandes nem para dados críticos.
2. **Base de dados local (`drift`)** — aguenta histórico e pesquisas. Contra:
   muito mais código e testes para guardar poucos valores.
3. **Ficheiro escrito por nós** — controlo total. Contra: teríamos de tratar
   erros e ficheiros estragados.

### Decisão
**Opção 1.** Quando houver login, os dados na nuvem ficam em **Firebase ou
Supabase**, a escolher depois de um spike (D-CONTAS).

- A versão no "Sobre" vem do `package_info_plus`, para não ser escrita à mão.
- A cópia de segurança do Android fica desligada (`allowBackup="false"`): a app
  diz que os dados ficam só no telemóvel.

### Consequências
- Quem reinstala a app volta a escolher. Ao trocar de telemóvel também, salvo se
  a transferência direta do fabricante copiar os dados das apps.
- Os nomes guardados das restrições não podem mudar; um teste confirma-o.
- Receitas guardadas ou histórico precisam de outra solução.
- Se a app tiver um tema diferente do telemóvel, o ecrã de arranque ainda segue
  o do telemóvel.

## ADR-025 — Versão da app em cada entrega
- **Estado:** Aceite
- **Data:** 2026-12-25
- **Issue:** #49

### Contexto
O Perfil mostra a versão da app, que estava em 0.1.0 desde o início. Era preciso
decidir quando muda.

### Opções consideradas
1. **Em cada entrega que muda a app** — sabe-se sempre que versão está no
   telemóvel. Contra: é mais um passo em cada PR.
2. **Só em marcos grandes** — menos trabalho. Contra: versões diferentes mostram
   o mesmo número.

### Decisão
**Opção 1**, no campo `version` do `app/pubspec.yaml` (`0.2.0+2`):
- novidade: sobe o número do meio (0.2.0 → 0.3.0);
- correção ou ajuste: sobe o último (0.2.0 → 0.2.1);
- publicação na loja: 1.0.0;
- o número depois do `+` sobe sempre um, porque o Android o exige para atualizar.

PRs que não mudam a app (documentação, CI, ferramentas) não mexem na versão.

### Consequências
- Dois PRs abertos ao mesmo tempo podem escolher o mesmo número: o segundo
  acerta-o antes do merge.
- O Perfil sai como 0.2.0, num PR à parte.

## ADR-026 — Várias fotos na mesma lista
- **Estado:** Aceite
- **Data:** 2026-12-25
- **Issue:** #54

### Contexto
Os ingredientes estão no frigorífico, na despensa e no congelador, e uma foto não
apanha tudo. O MVP previa só uma foto, e uma segunda recomeçava a lista.

### Opções consideradas
1. **A lista cresce foto a foto** — cada foto é analisada logo e junta-se à
   lista. Vê-se o que falta, e quem só quer uma foto não perde tempo. Contra: há
   uma espera e um pedido à IA por foto.
2. **Primeiro as fotos, depois a análise** — um só pedido e uma só espera.
   Contra: só no fim se sabe o que ficou por reconhecer, e falta testar o acerto
   com várias fotos juntas.
3. **Uma só foto** — fica como está, e o resto escreve-se à mão. Contra: dá mais
   trabalho a quem usa.

### Decisão
**Opção 1**, com estas regras:
- um ingrediente que apareça em mais do que uma foto fica uma só vez, no grupo
  por rever. A app não soma, porque pode ser o mesmo;
- se uma foto falhar, a lista mantém-se;
- no máximo 5 fotos por lista;
- a lista serve para uma refeição e não é guardada de um dia para o outro.

### Consequências
- Cada foto gasta um dos 500 pedidos por dia do plano gratuito, partilhados por
  todos os utilizadores ([ADR-009](#adr-009--modelo-de-visão-gemini-35-flash-lite-via-gemini-api)).
- O mesmo ingrediente com nomes diferentes em duas fotos pode aparecer repetido;
  o utilizador remove-o na revisão.
- Se o Android fechar a app com a câmara aberta, a lista perde-se: a app avisa que
  só recuperou a última foto.
