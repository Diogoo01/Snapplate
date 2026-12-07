# Spike 012 — Backend próprio para a chave do Gemini

- **Issue:** #22
- **Estado:** Concluído
- **Data de início / fim:** 2026-12-07 / 2026-12-07
- **Limite de tempo:** 4 h (ligeiramente excedido, com a experiência do tempo
  de CPU)

## Pergunta
Que backend próprio, gratuito, guarda a chave do Gemini e só aceita pedidos
da nossa app? ([ADR-012](../decisions.md#adr-012--proteção-da-chave-backend-próprio))

## Critério de sucesso
- [x] Comparadas 2–3 plataformas com plano gratuito, com limites e condições
  confirmados → Cloudflare Workers, Render e Cloud Run
- [x] Backend mínimo publicado que recebe uma foto e devolve o JSON do Gemini
  (prompt v3 + schema), com a chave só nos segredos do alojamento
- [x] Pedido sem prova válida de que vem da app é rejeitado → `401`
- [x] Latência medida e comparada com o S5 (4,3–7,8 s via Firebase AI Logic)
  → 3,5–7,5 s, igual
- [x] Decidido se é preciso Docker para empacotar o backend → não

## Abordagem
1. Comparar plataformas gratuitas e escolher uma com o utilizador.
2. Backend mínimo com a chave nos segredos do alojamento.
3. A app do `spike-s5/` passa a chamar o backend e envia o token do App Check;
   o backend verifica-o antes de chamar o Gemini.
4. Testar com e sem token e medir a latência.

## Plataformas comparadas (2026-12-07)
| | Cloudflare Workers | Render (web service) | Google Cloud Run |
|---|---|---|---|
| Sem cartão | Sim | Sim | **Não** (precisa de conta de faturação) |
| Limite de pedidos | 100 000/dia | 750 h de instância/mês | Quota mensal de CPU/memória |
| Adormece? | Não | **Sim**, após 15 min sem pedidos; acordar demora ~1 min | Escala para zero; arranque de poucos segundos |
| CPU por pedido | **10 ms** (a espera pela rede não conta) | 0,1 CPU partilhado | Até ao limite da quota |
| Linguagem | JavaScript/TypeScript | Qualquer (Docker) | Qualquer (Docker) |
| Docker | Não usa | Sim | Sim |

Excluídas: Koyeb (o plano gratuito passou a exigir cartão em 2026, segundo
fontes não oficiais), Firebase Cloud Functions (exige o plano Blaze),
Fly.io (sem plano gratuito para contas novas).

Fontes: [limites dos Workers](https://developers.cloudflare.com/workers/platform/limits/),
[Render Free](https://render.com/docs/free),
[Cloud Run pricing](https://cloud.google.com/run/pricing),
[Google Cloud Free](https://docs.cloud.google.com/free).

**Escolha para o spike (utilizador, 2026-12-07): Cloudflare Workers +
TypeScript.** Gratuito sem cartão, não adormece e tem margem de pedidos.
O risco a testar é o limite de 10 ms de CPU por pedido. Sem Docker nesta
plataforma.

Desenho do backend mínimo ([`spike-s12/src/index.ts`](../../spike-s12/src/index.ts)):
- `POST /identify` com a foto em base64 (texto) no corpo e os cabeçalhos
  `X-Photo-Type` e `X-Firebase-AppCheck`;
- o Worker verifica o token do App Check (JWT assinado pela Google, chaves
  públicas em `firebaseappcheck.googleapis.com/v1/jwks`) e recusa com 401 se
  falhar;
- se for válido, chama o Gemini com a chave guardada nos segredos do Worker
  e devolve o JSON.

## Resultados
Worker publicado em `snapplate-spike-api.<conta>.workers.dev`, com a chave
nos secrets da Cloudflare (`wrangler secret put`). A app do
[`spike-s5/`](../../spike-s5/) ganhou os botões "Backend S12" e "Backend sem
token". Testes no emulador (API 37), com as mesmas 3 fotos do S5.

### Pedidos sem prova válida: recusados
| Caso | Resultado |
|---|---|
| Sem token (`curl` e app) | `401 unauthorized` |
| Token inventado; JWT falsificado com `alg: none` | `401 unauthorized` |
| App com debug token não registado | O App Check nem emite o token (`403 App attestation failed`) |

### Pedidos da app com token: respondem
- O JSON chega à app e respeita o schema (o Gemini aplica o
  `responseJsonSchema`, como nas avaliações).
- Latência total na app: **3,5–7,5 s** nos pedidos sem sobrecarga, igual ao
  caminho do Firebase AI Logic medido na mesma sessão (6,2–8,1 s). Houve
  picos de 13–21 s nos dois caminhos.
- **O Gemini esteve muito sobrecarregado:** 6 de 17 pedidos ao backend deram
  `503`, que o Worker devolveu à app como `model_busy`. O mesmo aconteceu
  pelo Firebase (um pedido demorou 70 s). Confirma a recomendação do S5:
  novas tentativas com espera crescente e mensagem clara na app.

### Tempo de CPU do Worker (limite gratuito: 10 ms)
Medido com `wrangler tail` (fotos de 300–750 KB):

| Versão | CPU por pedido |
|---|---|
| 1. Lê o JSON com a foto (`request.json()`) e volta a montá-lo para o Gemini | 8–17 ms |
| 2. Encaminha a foto em streaming e verifica cada byte (base64) em JavaScript | 15–36 ms |
| 3. **Encaminha a foto com o `pipeTo` nativo, sem a ler** | **1–9 ms** |

- A verificação do token do App Check custa ~0 ms (pedido 401: 0 ms).
- Nenhum pedido acima de 10 ms foi cortado pela Cloudflare. O limite não
  parece ser aplicado ao milissegundo, mas não há garantia: com fotos
  maiores, as versões 1 e 2 podem dar erro 1102 ("Worker exceeded resource
  limits").
- **Compromisso da versão 3** (a publicada): o Worker não vê o conteúdo da
  foto. Quem tiver um token válido do App Check, ou seja a nossa app num
  dispositivo legítimo, pode meter JSON no lugar da foto e alterar o pedido
  ao Gemini (ex.: outro prompt). Ver "Conclusão".

### Docker
Não é usado: os Workers correm em isolates V8 e publicam-se com
`wrangler deploy`. A Cloudflare tem uma oferta de contentores, mas só no
plano pago.

## Limites e condições do plano gratuito
- **Workers Free:** 100 000 pedidos/dia (reinicia à meia-noite UTC),
  10 ms de CPU por pedido, 128 MB de memória, sem cartão.
- **Subdomínio `workers.dev`** gratuito; não é preciso domínio próprio.
- **Secrets** encriptados na Cloudflare; o `wrangler secret list` só mostra
  nomes.
- **Registos:** o `wrangler tail` mostra o estado e o tempo de cada pedido,
  sem o corpo. A persistência de logs (Workers Logs) está desligada por
  omissão e não foi ativada; as fotos não ficam guardadas.
- **A quota do Gemini não muda:** o backend usa a chave da Gemini API, com os
  limites do plano gratuito (15 pedidos/min, 500/dia por projeto) e os
  mesmos termos de uso dos dados (EEA, risco aceite no ADR-009).
- **Instalação no Windows:** o PowerShell desta máquina bloqueia o
  `npx.ps1` (política `AllSigned`); usa-se `npx.cmd`. O npm 11 pede
  aprovação dos scripts de instalação do `esbuild` e do `workerd`
  (`allowScripts` no `package.json`).

## Conclusão
**Cloudflare Workers + TypeScript serve como backend próprio gratuito:**
- a chave do Gemini fica nos secrets da Cloudflare e nunca chega à app;
- só pedidos com um token válido do App Check passam (o que o S5 provou
  passa a proteger o nosso backend);
- a latência é igual à do Firebase AI Logic;
- não adormece e não precisa de Docker.

O limite de 10 ms de CPU obriga a não ler a foto no Worker. O utilizador
aceitou o risco que daí resulta (só quem já passa o App Check o pode
explorar), com uma condição: **antes de publicar a app**, testar o envio
pela Files API do Gemini, em que a foto vai em binário e não há nada para
injetar.

Recomendações:
- Na app: novas tentativas com espera crescente para `model_busy` e
  `quota_exceeded`, e mensagem clara ao utilizador.
- Antes de publicar: Files API (acima), limite de pedidos por dispositivo no
  Worker e Play Integrity em vez do debug provider.
- Manter o prompt e o schema numa só fonte (`evals/`), como neste spike: o
  Worker importa-os diretamente, por isso o que se avalia é o que corre.

Decisão resultante: [ADR-013](../decisions.md#adr-013--backend-cloudflare-workers--typescript).
