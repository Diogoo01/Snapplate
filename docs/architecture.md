# Arquitetura

> Documento vivo. Só descreve o que já foi **decidido** (ver
> [decisions.md](decisions.md)). O que está por decidir aparece marcado.

## Fluxo principal (conceptual)

```
Foto ──► Identificação de ingredientes (LLM) ──► Revisão pelo utilizador
                                                        │
                                                        ▼
            Calorias por dose ◄── Receitas ◄── Ingredientes confirmados
```

## Componentes
| Componente | Responsabilidade | Estado |
|---|---|---|
| App Android | UI, captura de foto, revisão, apresentação de receitas | Flutter ([ADR-016](decisions.md#adr-016--app-em-flutter-em-vez-de-kotlin-nativo)); captura com `image_picker`, foto a 1024 px ([ADR-017](decisions.md#adr-017--captura-com-image_picker-foto-a-1024-px-q85)); resto da stack por decidir (D5–D8, D10) |
| Integração LLM | Identificar ingredientes e gerar receitas | Identificação: Gemini 3.5 Flash-Lite ([ADR-009](decisions.md#adr-009--modelo-de-visão-gemini-35-flash-lite-via-gemini-api)); resposta com JSON Schema ([ADR-010](decisions.md#adr-010--formato-da-resposta-json-schema-na-api--validação-na-app)); receitas: Gemini 3.5 Flash-Lite ([ADR-014](decisions.md#adr-014--receitas-geradas-pelo-gemini-35-flash-lite)) |
| Backend / proteção da chave | Evitar chave da API exposta na app | Backend próprio que guarda a chave ([ADR-012](decisions.md#adr-012--proteção-da-chave-backend-próprio)): Cloudflare Worker em TypeScript que verifica o App Check ([ADR-013](decisions.md#adr-013--backend-cloudflare-workers--typescript)) |
| Dados nutricionais | Calcular calorias por dose | Tabela do INSA, com a estimativa do Gemini como recurso ([ADR-015](decisions.md#adr-015--calorias-tabela-do-insa--estimativa-do-gemini-como-recurso)) |

## Diagramas
A criar em [diagrams/](diagrams/) depois dos spikes S1 e S5.
