# Spike S13 — Flutter com App Check e envio de foto

- **Issue:** #26
- **Estado:** Concluído
- **Limite de tempo:** 3 h
- **Data de início / fim:** 2026-12-22 / 2026-12-22

## Pergunta
Uma app Flutter consegue escolher ou tirar uma foto, reduzi-la e enviá-la ao
nosso Worker com um token App Check válido?

## Critério de sucesso
- [x] No Android, a app obtém um token App Check e o Worker aceita o pedido
  (e recusa-o sem token)
- [x] A app mostra os ingredientes identificados numa foto
- [x] A mesma UI abre no browser com dados de exemplo
- [x] Limitações dos plugins documentadas

## Abordagem
App mínima em [`spike-s13/`](../../spike-s13/), com Flutter 3.50.2 e os plugins
`firebase_core` 5.3.0, `firebase_app_check` 0.5.3, `image_picker` 1.2.4 e
`http` 1.7.0. O Worker é o do spike S12, sem alterações. A UI depende de uma
interface (`IngredientService`) com duas implementações: o Worker (Android) e
dados de exemplo (browser).

Usa o mesmo `applicationId` do spike S5, por isso aproveita a app Firebase e o
debug token já registados.

## Resultados
Testado no emulador Android e no browser integrado do Claude Code (Chromium).

| Teste | Resultado |
|---|---|
| Android, galeria, com token | HTTP 200, "leite", foto de 95 KB, 2,0 s (depois de 2 respostas 503 do Gemini) |
| Android, galeria, sem token | HTTP 401 `unauthorized` |
| Android, câmara do sistema, com token | HTTP 200, 0 ingredientes (a câmara do emulador é virtual), 3,3 s |
| Browser, dados de exemplo | Escolhe a foto e mostra 3 ingredientes, com aviso "Confirmar" no de baixa confiança |

- O `image_picker` abre o Photo Picker e a câmara do sistema **sem pedir a
  permissão da câmara**, e reduz a foto (1024 px, q85) sem código nosso.
- Os 503 confirmam que a app precisa de repetir o pedido com espera, como já
  se tinha visto no S5.

### Limitações e problemas encontrados
- **Windows com o projeto no D: e os plugins no C::** o build Android falha
  com "Could not close incremental caches". Resolve-se com
  `kotlin.incremental=false` em `android/gradle.properties`.
- O primeiro build Android instalou sozinho o Android SDK Platform 34.
- O Android pode fechar a app enquanto a câmara está aberta. O `image_picker`
  recupera a foto com `retrieveLostData()`, que a app final deve chamar.
  Não foi testado.
- O `firebase_app_check` ainda está na versão 0.x: a API pode mudar.

### Por testar
- Play Integrity (só foi usado o debug provider).
- Um telemóvel real, com fotos da câmara.
- Tempos do CI com Flutter (ADR-008).

## Condições do plano gratuito
Os plugins são gratuitos. As quotas são as do S5 (App Check) e do S12
(Cloudflare Workers).

## Conclusão
**Sim.** A app Flutter faz o fluxo completo com o Worker atual, sem alterações
no backend. Confirma-se a [ADR-016](../decisions.md#adr-016--app-em-flutter-em-vez-de-kotlin-nativo).

Fica para a app final: a interface com dados de exemplo (para desenvolver a UI
no browser), a repetição em caso de 503 e o `retrieveLostData()`.
