# Spike S6 — Captura e compressão de imagem

- **Issue:** #9
- **Estado:** Concluído
- **Limite de tempo:** 2 h
- **Data de início / fim:** 2026-12-11 / 2026-12-22

## Pergunta
Que forma de captura em Flutter (`image_picker` ou `camera`), e que
resolução/compressão de imagem equilibra qualidade, latência e tokens?

## Critério de sucesso
- [x] Resolução e qualidade JPEG com números (tamanho, latência, precisão)
- [x] Prós e contras de `image_picker` vs `camera` documentados

## Abordagem
1. [`spike-s6/make_variants.py`](../../spike-s6/make_variants.py) cria 6 versões
   das 12 fotos de avaliação (fora do git).
2. `evals/run.py` com a opção nova `--photos-dir`, 2 corridas por versão; mais 2
   corridas para 1024, 768 e 512 px (q85), porque as diferenças eram pequenas.
3. As duas formas de captura na app [`spike-s13/`](../../spike-s13/), no emulador.

O spike começou em Kotlin; a parte da captura foi refeita em Flutter depois da
[ADR-016](../decisions.md#adr-016--app-em-flutter-em-vez-de-kotlin-nativo).

## Resultados: resolução
`gemini-3.5-flash-lite`, 12 fotos. O original tem 2016 px no lado maior.

| Versão | Tamanho mediano | Acerto médio | Acerto por corrida | Latência mediana |
|---|---|---|---|---|
| Original | 412 KB | 80,5 % | 80, 81 | 8,0 s |
| 1536 px, q85 | 264 KB | 81,1 % | 82, 80 | 6,1 s |
| **1024 px, q85** | 128 KB | 81,0 % | 81, 81, 81, 82 | 5,5 s |
| 1024 px, q60 | 67 KB | 77,3 % | 77, 77 | 3,3 s |
| 768 px, q85 | 75 KB | 76,2 % | 71, 80, 72, 83 | 3,8 s |
| 512 px, q85 | 39 KB | 78,4 % | 81, 79, 77, 77 | 2,6 s |

- **Até 1024 px (q85) não se perde acerto**, com menos de um terço do tamanho.
  Abaixo disso o acerto desce 3 a 5 pontos ou varia mais entre corridas.
- **Os tokens são sempre 1430** por pedido: reduzir a foto não poupa quota.
- **A latência depende sobretudo da carga do Gemini:** a mesma versão
  (1024 px, q85) deu 6,3 s num dia e 3,8 s noutro. Não serve para escolher.
- São só 12 fotos: diferenças de 1 ou 2 pontos não significam nada.

## Resultados: captura
| | `image_picker` 1.2.4 | `camera` 0.12.2 |
|---|---|---|
| Como funciona | Abre a galeria (Photo Picker) e a câmara do sistema | Câmara dentro da app (CameraX no Android) |
| Galeria | Sim | Não: precisa do `image_picker` na mesma |
| Permissões | Nenhuma | Câmara; também junta microfone e armazenamento ao manifesto |
| Reduzir a foto | Incluído (`maxWidth`, `imageQuality`) | Não: só tamanhos predefinidos |
| Foto no emulador | 768x1024 | 720x1280 (preset `veryHigh`) |
| Código nosso | Uma chamada | ~120 linhas: pré-visualização, ciclo de vida, erros |
| Dicas durante a captura | Só antes de abrir a câmara | Possível sobre a imagem |

- Com o `camera` instalado, a permissão passa a estar no manifesto e **até a
  câmara do sistema a pede**; se for recusada, nenhuma das duas funciona.
- O ciclo de vida do `camera` é fácil de errar: na nossa versão, recusar a
  permissão fazia o pedido aparecer outra vez.
- O aviso sobre como tirar uma boa foto ([visão](../vision.md)) aparece **antes**
  da foto, por isso não obriga a ter câmara dentro da app.

### Por testar
- Câmara de um telemóvel real (a do emulador é virtual).
- `retrieveLostData()` do `image_picker`, quando o Android fecha a app enquanto
  a câmara está aberta.

## Condições do plano gratuito
Os dois plugins são gratuitos e do projeto Flutter. Quota do Gemini: a do S1.

## Conclusão
**`image_picker`, com a foto reduzida a 1024 px no lado maior e JPEG com
qualidade 85.** O plugin cobre a galeria e a câmara sem permissões e já reduz a
foto. A 1024 px o acerto é igual ao do original, com menos de um terço do
tamanho.

Fica para a app: mostrar o aviso antes de abrir a câmara, chamar
`retrieveLostData()` ao arrancar e testar num telemóvel real.

Decisão resultante: [ADR-017](../decisions.md#adr-017--captura-com-image_picker-foto-a-1024-px-q85) (D9).
