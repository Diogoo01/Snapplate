# Spike 008 — Screenshot tests com golden tests do Flutter

- **Issue:** #10
- **Estado:** Em curso (falta a decisão D17)
- **Data de início / fim:** 2026-12-25 /
- **Limite de tempo:** 2 h

## Pergunta
Os screenshot tests (golden tests do Flutter) correm bem no CI?

## Critério de sucesso
- [x] Um teste de screenshot a passar no CI
- [x] Uma alteração visual faz o teste falhar de forma visível no PR

## Abordagem
1. Testar 4 ecrãs (Início, Ingredientes, Receitas, Receita), nos temas claro e
   escuro: 8 imagens de 360 × 740.
2. Comparar no CI (Linux) imagens desenhadas no Windows.
3. Medir mudanças pequenas e ver se uma tolerância as distingue do ruído.
4. Usar imagens desenhadas pelo CI e provocar uma mudança.

Só usa o `flutter_test`, que já temos: nenhuma biblioteca nova.

## Resultados

### O sistema operativo muda as imagens
A mesma app, com a mesma versão do Flutter, não dá imagens iguais no Windows e
no Linux. A diferença está no contorno das letras e dos ícones.

| Comparação | Píxeis diferentes |
|---|---|
| Windows com Windows, sem mudanças | 0 % |
| **Windows com Linux, sem mudanças** | **3,7 % a 4,9 %** |
| Mudança real: tom do laranja | 1,6 % a 3,6 % |
| Mudança real: uma palavra numa frase | 0,11 % |

Uma tolerância que aceite o ruído (5 %) deixa passar as duas mudanças reais. As
imagens de referência têm de vir do mesmo sistema que as compara.

### Mudança real apanhada durante o spike
O PR #55 mudou o ecrã Início enquanto o spike corria. O CI testa a branch já
junta com a `main`, por isso o Início falhou logo, com 43 % de diferença. Isto
mostra também o custo: **um PR que mude um ecrã obriga a atualizar as imagens**,
e dois PRs abertos que mudem o mesmo ecrã entram em conflito nelas.

### No CI, com imagens desenhadas pelo CI
| Corrida | Resultado |
|---|---|
| Sem mudanças | As 8 imagens passam; CI completo em 2 min 39 s |
| Tom do laranja mudado de propósito | 5 imagens falham (0,8 % a 3,7 %); CI vermelho em 1 min 33 s |

- Na mudança de cor, **só os golden tests falharam**: os outros 156 testes
  passaram.
- As imagens são estáveis: em corridas diferentes, as dos ecrãs que não mudaram
  saíram iguais, byte a byte.
- Quando falha, o PR fica vermelho, o resumo da corrida lista os ecrãs que
  mudaram, e o artefacto `golden-images` traz o antes, o depois e a diferença.
- As 8 imagens ocupam 315 KB e, no Windows, demoram cerca de 4 s.

### Como atualizar as imagens
No Windows os testes são saltados. Quando uma mudança é desejada, descarrega-se
o artefacto `golden-images` e copia-se `goldens/` para `app/test/goldens/`. O PR
mostra depois o antes e o depois de cada imagem.

### Limites encontrados
- Os testes do Flutter desenham as sombras como um contorno sólido: a ilha de
  navegação aparece com uma borda cinzenta que não existe na app.
- As letras e os ícones têm de ser carregados no teste; sem isso, saem caixas.
- Os testes desenham só a app: não apanham a barra do Android nem o teclado.
- Uma versão nova do Flutter pode mudar as imagens todas de uma vez.

## Limites e condições do plano gratuito
Sem custos: o repositório é público (ver [spike 007](007-github-actions-ci.md))
e não há serviços externos.

## Conclusão
Sim, correm bem no CI, desde que as imagens de referência sejam as do CI.
Apanham mudanças que os outros testes não veem, mas cada mudança de aspeto custa
mais uma volta ao CI para atualizar as imagens.

Opções para a decisão D17:

| Opção | A favor | Contra |
|---|---|---|
| **A. Poucos ecrãs, imagens do CI** (as 8 deste spike) | Apanha mudanças de aspeto sem querer; antes e depois visíveis no PR | Atualizar imagens a cada mudança de aspeto; não corre no Windows |
| **B. Só os testes atuais** | Nada para manter | Cores, ícones e espaços podem mudar sem ninguém dar conta |
| **C. Todos os ecrãs e tamanhos** | Cobertura máxima | Muitas imagens para atualizar, com a app ainda a mudar todas as semanas |

Recomendação: **A**. Decisão: por tomar (D17).
