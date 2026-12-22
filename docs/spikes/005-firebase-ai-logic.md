# Spike 005 — Firebase AI Logic com App Check

- **Issue:** #6
- **Estado:** Concluído
- **Data de início / fim:** 2026-12-05 / 2026-12-07
- **Limite de tempo:** 3 h (ligeiramente excedido: a configuração na consola
  e uma sobrecarga do Gemini custaram mais do que o previsto)

> **Nota (2026-12-22):** feito em Kotlin, antes da mudança para Flutter
> ([ADR-016](../decisions.md#adr-016--app-em-flutter-em-vez-de-kotlin-nativo)). Fica como registo.

## Pergunta
O Firebase AI Logic com App Check protege a chave da API sem backend próprio,
no plano gratuito?

## Critério de sucesso
- [x] App Android de teste chama o Gemini via Firebase AI Logic
  → 3 fotos, respostas em 4,3–7,8 s, sempre dentro do schema
- [x] Pedido sem App Check válido é rejeitado
  → `403 App attestation failed`
- [x] Confirmado que tudo funciona no plano Spark (gratuito) e em que condições
  → ver "Limites e condições"
- [x] Decidido se `google-services.json` pode ser commitado num repositório
  público → **não**: fica fora do git e, no CI, vem de um GitHub Secret
  ([ADR-012](../decisions.md#adr-012--proteção-da-chave-backend-próprio))

## Abordagem
1. Projeto Firebase novo `snapplate` (plano Spark), com o AI Logic ativo e o
   fornecedor **Gemini Developer API** (o Vertex AI exige o plano Blaze).
2. App descartável em [`spike-s5/`](../../spike-s5/), em Kotlin + Compose:
   - um botão abre o Photo Picker, e a foto é enviada ao
     `gemini-3.5-flash-lite` ([ADR-009](../decisions.md#adr-009--modelo-de-visão-gemini-35-flash-lite-via-gemini-api));
   - o pedido leva o prompt v3 e o schema das avaliações, convertido para a
     classe `Schema` do SDK ([ADR-010](../decisions.md#adr-010--formato-da-resposta-json-schema-na-api--validação-na-app));
   - o ecrã mostra o JSON devolvido e o tempo de resposta.
3. App Check com o **debug provider** e tokens de uso único
   (`useLimitedUseAppCheckTokens = true`). O Play Integrity ficou registado na
   consola, mas não foi testado (ver abaixo).
4. Testes no emulador (API 37):
   - **teste 1:** debug token não registado, o pedido tem de ser recusado;
   - **teste 2:** debug token registado, o pedido tem de responder.

Versões: Firebase BoM 35.2.0, plugin `google-services` 4.6.0.

## Resultados

### Teste 1 — sem App Check válido: recusado
- O App Check recusa o debug token não registado
  (`Debug token was rejected by server`, `403 App attestation failed`).
- Sem token, o pedido ao AI Logic é recusado
  (`403 PERMISSION_DENIED — Permission denied on the service`).
- O mesmo acontece com um pedido feito à mão (`curl`) só com a chave do
  `google-services.json`: **a chave sozinha não chega para usar o Gemini.**

### Teste 2 — com o debug token registado: responde
| Foto | Latência | Itens devolvidos |
|---|---|---|
| Pacote de leite | 4,3 s | 1: leite meio-gordo |
| Despensa | 7,8 s | 4: óleo alimentar, farinha, polpa de tomate, chá |
| Fruta | 5,7 s | 5: laranja, limão, caqui, romã, abacate |

A latência inclui descodificar a foto no telemóvel e é próxima da medida nas
avaliações com chamadas diretas (mediana de 4,2 s). O JSON cumpriu sempre o
schema.

### Descobertas
- **A ativação do AI Logic demora alguns minutos a propagar.** Nesse
  intervalo aparecem erros que enganam: primeiro `Permission denied on the
  service` e depois `serviceusage.services.use`, que sugere um problema de
  permissões IAM. Basta esperar.
- **O Gemini gratuito tem períodos de sobrecarga.** Durante ~15 minutos,
  todos os pedidos voltaram com `503 high demand` (pela app e também
  diretamente pela Gemini API, com outra chave). A app tem de:
  - tentar outra vez com espera crescente;
  - mostrar uma mensagem clara ao utilizador ("o serviço está ocupado, tenta
    daqui a pouco") em vez de um erro genérico.
- **O `Schema` do SDK suporta menos do que o JSON Schema.** Não tem
  `minimum`/`maximum` nem `additionalProperties`. Os limites (ex.:
  `confidence` entre 0 e 1) ficam na validação da app, como o ADR-010 já
  previa.
- **O debug token vive nos dados da app.** Reinstalar a app gera um token
  novo, que tem de ser registado outra vez. O token é secreto: não pode ir
  para o repositório e deve ser apagado na consola quando deixar de ser
  usado.
- **Play Integrity não testado.** Só funciona com a app instalada a partir da
  Play Store, ou com um teste interno na Play Console, que ainda não temos.
  Fica para quando houver uma versão para testers. O tempo de vida (TTL) do
  token ficou no valor por omissão (1 h).

## Limites e condições do plano gratuito
- **Spark + Gemini Developer API funciona sem cartão.** A chave do Gemini
  fica do lado da Google, nunca na app.
- **Quotas:** são as do plano gratuito da Gemini API, por projeto e
  partilhadas por todos os utilizadores. Para o `gemini-3.5-flash-lite`:
  15 pedidos/min e 500 pedidos/dia (ver
  [001-gemini-vision.md](001-gemini-vision.md)). O AI Logic acrescenta um
  limite **por utilizador**, de 100 pedidos/min por omissão, configurável.
- **App Check obrigatório:** desde 2 de novembro de 2026, o Firebase aplica o
  App Check ao AI Logic em todos os projetos. Sem ele, os pedidos são
  recusados.
- **Tokens de uso único:** recomendados para o AI Logic. Cada token só serve
  para um pedido, o que dificulta reutilizar um token roubado.
- **SDK mínimo:** Android 7.0 (API 24).
- **Uso dos dados (EEA):** continuam a aplicar-se os termos da Gemini API no
  plano gratuito. Para apps oferecidas a utilizadores no Espaço Económico
  Europeu, os termos exigem serviços pagos. É o risco já aceite no ADR-009, a
  rever antes de publicar.
- O `google-services.json` não é secreto segundo a documentação do Firebase:
  a chave que lá está só identifica o projeto e não autoriza nada sozinha.
  O teste 1 confirma-o: com ela e sem App Check, o pedido é recusado.

## Conclusão
**Sim.** O Firebase AI Logic com App Check protege a chave sem backend
próprio e no plano gratuito:
- a chave do Gemini nunca está na app;
- pedidos sem uma prova válida de que vêm da nossa app são recusados;
- a latência é igual à das chamadas diretas.

Mesmo assim, a decisão foi ter um **backend próprio**
([ADR-012](../decisions.md#adr-012--proteção-da-chave-backend-próprio)),
pela independência do fornecedor de IA e pela aprendizagem. O que este
spike provou continua útil:
- o AI Logic fica como plano B, já testado;
- o App Check pode proteger o nosso backend: a app envia o token e o servidor
  verifica-o (a testar no spike S12,
  [#22](https://github.com/Diogoo01/Snapplate/issues/22), que inclui o
  Docker previsto na issue).

Recomendações:
- Na app, tratar os erros 503 e de quota com novas tentativas e mensagens
  claras (vale para qualquer caminho até ao Gemini).
- Configurar o Play Integrity quando houver um teste interno na Play Console,
  e repetir o teste 1 com ele.
- Rever o limite por utilizador e as quotas antes de publicar.

Decisão resultante: [ADR-012](../decisions.md#adr-012--proteção-da-chave-backend-próprio) (D12).
