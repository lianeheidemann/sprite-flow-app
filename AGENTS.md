# Guia do projeto

Regras para quem altera este repositório, pessoa ou agente de IA. O foco é manter todas as telas com a mesma aparência.

Como rodar e como o código funciona: [`code/README.md`](code/README.md).

## Princípio

As interfaces são **sempre minimalistas, modernas e intuitivas, com o mínimo de texto possível**.

- Prefira um ícone conhecido a uma palavra, e uma palavra a uma frase. O nome completo vai no `tooltip`.
- Não escreva instruções na tela. Se um controle precisa de explicação, simplifique o controle; se ainda precisar, ponha o texto em um `SfHelpIcon` ao lado do título.
- Não repita a mesma opção em dois lugares da tela.
- Mostre só o que funciona. Nada de botões ou abas para recursos que ainda não existem.
- A v1 é referência de **funcionamento**, nunca de interface.

## Regras gerais

1. **O pedido mais recente da responsável pelo projeto vale** sobre este guia, as imagens e o Figma. Quando ele mudar um padrão, atualize este arquivo no mesmo commit.
2. **Use os tokens** de `code/lib/core/theme/`. Não escreva cor, tamanho de fonte, espaçamento ou raio direto na tela. Se faltar um valor, crie o token.
3. **Use os componentes `Sf*`** de `code/lib/core/widgets/`. Crie um novo só quando nenhum servir, na mesma pasta.
4. **Todo texto visível** fica em `code/lib/core/l10n/`, em português e inglês. Botão só com ícone precisa de `tooltip`.
5. **Teste em larguras de 320, 360 e 425**, e em 320 com a interface a 120%. Nada pode ser cortado nem ficar embaixo dos botões do Android (`showSystemBars`, nos testes).
6. **Nas capturas das telas**, use a folha `assets/sprites/sprite-1-svg-motion-gallery-v1 .png`. A ferramenta em `code/tool/screenshots/` já a usa.
7. **Respeite as dependências** entre as pastas, descritas em [`code/README.md`](code/README.md#dependências).
8. **Antes do commit**, siga "Antes de enviar" em [`code/README.md`](code/README.md#antes-de-enviar).
9. **Trabalhe só na branch `develop`.** A `main` recebe as mudanças quando a responsável pelo projeto pedir.

## Antes de implementar

Antes de escrever código novo, pense nestes cinco pontos e só então comece:

| Ponto | O que perguntar |
| --- | --- |
| **Versionamento** | É correção, função nova ou mudança grande? Que número e que linha do `CHANGELOG.md` isso pede? Cabe em commits pequenos, um por assunto? Veja [Versão](#versão). |
| **Reusabilidade** | Já existe um componente `Sf*`, um token ou uma função que resolve? Se for criar, outra tela poderia usar sem mudar nada? |
| **Modularização** | Em que etapa e camada isso entra? Cada arquivo tem uma só responsabilidade? As [dependências](code/README.md#dependências) continuam respeitadas? |
| **Refatoração** | O código em volta precisa ser ajustado antes, para a mudança entrar sem remendo nem repetição? Sobra algo sem uso para remover? |
| **Manutenibilidade** | Outra pessoa entenderia pelos nomes, sem explicação? Há um teste que falharia se isso quebrasse? A documentação continua certa? |

Refatore só o que a mudança pede. Uma melhoria maior vai em um commit próprio, combinada antes.

## Versão

O número fica em `version`, no [`code/pubspec.yaml`](code/pubspec.yaml), e segue o versionamento semântico:

| Mudança | Exemplo |
| --- | --- |
| Correção, sem novidade | 2.1.0 → 2.1.1 |
| Função ou opção nova | 2.1.1 → 2.2.0 |
| Mudança grande, que altera o jeito de usar o app | 2.2.0 → 3.0.0 |

- Toda mudança que a pessoa percebe entra no [`code/CHANGELOG.md`](code/CHANGELOG.md), no mesmo commit, na versão marcada como "Não publicada".
- Suba o número na primeira mudança depois de uma publicação.
- Ao publicar, troque "Não publicada" pela data. O workflow **Release** usa essa versão quando o campo fica vazio.

## Referências visuais

| Imagem | Mostra |
| --- | --- |
| [`grade.jpg`](docs/referencias/grade.jpg) | cards, contadores, controles deslizantes, chave e botão principal |
| [`editor.jpg`](docs/referencias/editor.jpg) | reprodução, miniaturas, painel inferior e abas |

As medidas abaixo são em pixels lógicos, para uma tela de **425 de largura**. Valores com **≈** foram medidos nas imagens e ainda não têm token.

As imagens são anteriores a estas decisões, que valem sobre elas:

- não existem os ícones de compartilhar e de tema;
- as setas de voltar e ir ficam no canto superior direito;
- a grade não mostra o nome do arquivo nem os botões `−` e `+` nas bordas da prévia;
- a prévia da grade tem cantos retos e, abaixo dela, à direita, os ícones de recorte e de borracha e os que trocam a cor do fundo (padrão, branco e preto; só em folhas com transparência) e a das linhas (branco, preto e vermelho);
- "Espaçamento" altera o vão entre os quadros.

## Fonte

**Inter**, em todas as telas. Tokens em `app_typography.dart`; na tela, use o estilo do tema (`Theme.of(context).textTheme`).

| Uso | Tamanho | Peso | Estilo do tema |
| --- | --- | --- | --- |
| Nome do app na barra superior | 17 | 500 | `titleLarge` |
| Botão principal | 15 | 500 | `labelLarge` |
| Título de card | 14 | 500 | `titleMedium` |
| Legenda e rótulo de controle | 13 | 400 | `bodyMedium` |
| Contador, aba e botão secundário | 12 | 500 | `labelMedium` |
| Texto auxiliar ("1 / 16", "100%") | 11 | 400 | `bodySmall` |
| Chip | 10 | 500 | `labelSmall` |

## Cores

O app tem **só o tema escuro**. Tokens em `app_colors.dart`; na tela, use `colorScheme` ou `context.sf`.

| Uso | Token | Cor |
| --- | --- | --- |
| Fundo da tela | `background` | `#0A1220` |
| Fundo de card e painel | `surface` | `#111B30` |
| Fundo de contador, miniatura e botão pequeno | `surfaceInput` | `#0F1930` |
| Fundo de campo de texto | `surfaceField` | `#0E1830` |
| Borda de card e de campo | `outline` | `#21406B` |
| Divisória e fundo da barra de abas | `divider` | `#263552` |
| Botão principal e borda de item selecionado | `primary` | `#4188F7` |
| Botão secundário | `secondary` | `#214F97` |
| Fundo de item selecionado | `selected` | `#173F7A` |
| Fundo de ferramenta em uso, com opção própria | `toolSelected` | `#0A4AB0` |
| Fundo de chip informativo | `accentChip` | `#2A538F` |
| Chave ligada | `toggleOn` | `#4C91FF` |
| Texto e ícone principais | `onSurface` | `#E9F1FF` |
| Texto e ícone secundários | `onSurfaceMuted` | `#758298` |
| Controle deslizante: parte ativa e botão | `sliderActive` | `#FFFFFF` |
| Controle deslizante: trilho | `sliderTrack` | `#4C4757` |
| Linha do tempo: trilho e botão | `scrubTrack`, `scrubThumb` | `#303747`, `#777777` |
| Alça do painel inferior | `panelHandle` | `#5B6986` |
| Linhas da grade, à escolha | `gridWhite`, `gridBlack`, `gridRed` | `#E9F1FF`, `#000000`, `#FF3B3B` |
| Fundo da grade, à escolha | nenhum, `gridBackgroundWhite`, `gridBlack` | o do card, `#FFFFFF`, `#000000` |
| Cores prontas do pincel | `brushPalette` | dez cores |
| Fundo xadrez (transparência) | `checkerDark`, `checkerLight` | `#454545`, `#555555` |

## Espaçamento

Tokens em `app_dimens.dart`.

| Token | Valor | Uso |
| --- | --- | --- |
| `gapXs` | 4 | ícone e texto no mesmo elemento |
| `gapSm` | 8 | rótulo e controle, botões vizinhos |
| `gapMd` | 14 | entre cards e entre grupos dentro do card |
| `gapLg` | 22 | entre blocos diferentes da tela |
| `gutter` | 14 | margem lateral da tela |
| `cardPadding` | 14 | espaço interno do card |

## Arredondamento e bordas

| Token | Raio | Uso |
| --- | --- | --- |
| `radiusCard` | 12 | card e cantos superiores do painel |
| `radiusButton` | 10 | botões principal e secundário |
| `radiusControl` | 8 | contador, aba, miniatura, campo e área da imagem |
| `radiusChip` | 6 | chip |

A prévia da grade tem **cantos retos**, para mostrar o contorno inteiro.

Toda borda tem **1 px**, menos a do círculo escolhido na paleta e a da ferramenta em uso. Não use sombra: a separação vem da cor de fundo e da borda. A única exceção é o brilho da ferramenta em uso (`SfToolButton`).

## Tamanhos

| Elemento | Medida | Token |
| --- | --- | --- |
| Barra superior | 68 de altura | `appBarHeight` |
| Logo | 36 × 34 | `logoWidth`, `logoHeight` |
| Ícone da barra superior | 20,5, em área de 34 × 34 | `appBarIconSize`, `appBarActionSize` |
| Botão principal | 34 de altura | `buttonHeight` |
| Botão secundário | 30 de altura | `secondaryButtonHeight` |
| Contador: botões − e + | 38 × 23 | `stepperButtonWidth`, `controlHeight` |
| Contador: valor | 92 × 23, ou a largura disponível, com mínimo de 40 | `stepperValueWidth`, `stepperValueMinWidth` |
| Aba | 29 de altura | `tabHeight` |
| Chip informativo e pílula | 17 de altura | `chipHeight` |
| Chip de escolha | 34 de altura | `buttonHeight` |
| Ícone que troca de cor | 18, em botão de 34 × 34 | `colorButtonIconSize`, `colorButtonSize` |
| Ferramenta em uso | 64 × 40, com mínimo de 44 em telas estreitas; borda de 2; raio 14 | `toolWidth`, `toolMinWidth`, `toolHeight`, `toolBorder`, `radiusTool` |
| Cor dentro da ferramenta | 28 × 22, em área de toque de 40 × 34 | `compactColorChipWidth`, `compactColorChipHeight`, `compactColorWidth` |
| Círculo de paleta | 38; borda de 3 no escolhido | `swatchSize`, `swatchSelectedBorder` |
| Área de cor: retângulo, faixa e seus botões | 140 e 10 de altura; 18 e 24 | `colorAreaHeight`, `hueBarHeight`, `colorCursorSize`, `hueThumbSize` |
| Campo só com números | 92 de largura; 72 para `%` | `numberFieldWidth`, `percentFieldWidth` |
| Miniatura do resumo, em Exportar | 64 × 64 | `exportThumbSize` |
| Área da imagem, em Pré-visualizar | 230 de altura | `previewHeight` |
| Recorte: canto, e distância em que o dedo pega a borda | raio de 6; 20 | `cropHandleRadius`, `cropHandleReach` |
| Chave | 48 × 23 | em `SfToggle` |
| Controle deslizante | trilho de 3, botão de 16 | em `SfSliderRow` |

Exceção: na prévia da importação, "Escolher outro arquivo" tem 34 e "Continuar" tem 51 (`importContinueHeight`).

## Componentes

| Peça | Componente | Padrão |
| --- | --- | --- |
| Estrutura da tela | `SfScaffold` | barra superior, conteúdo e divisória no rodapé |
| Barra superior | `SfAppBar` | logo e nome à esquerda; ações e setas à direita |
| Card | `SfCard` | título à esquerda; chave ou seta de recolher à direita |
| Botão principal | `SfPrimaryButton` | largura toda; a ação que leva adiante |
| Botão secundário | `SfSecondaryButton` | alternativa à ação principal |
| Botão de ícone | `SfIconButton` | sobre `surfaceInput`; quadrado ou com largura própria |
| Ícone que liga e desliga | `SfIconToggle` | sem fundo; claro ligado, apagado desligado |
| Contador | `SfStepper` | rótulo em cima; `−`, valor, `+` |
| Controle deslizante | `SfSliderRow` | rótulo em cima, valor ou campo à direita dele; `−` e `+` nas pontas só no editor; azul e com marcas em Tamanho da interface |
| Medida em pixels | `SfPixelSlider` | `SfSliderRow` com pixels inteiros, a partir de zero |
| Conteúdo com botões no fundo | `SfPageBody` | os cards rolam; os botões ficam sempre visíveis |
| Menu | `showSfMenu` | abre abaixo do elemento segurado; ícone e uma palavra por opção |
| Círculo de paleta | `SfSwatch` | cor, degradê ou ícone; ✓ e borda `primary` no escolhido |
| Área de cor | `SfColorArea`, `SfHueBar` | escolhe qualquer cor; o anel marca o ponto |
| Janela | `SfDialog` | no meio da tela, com até 360 de largura; a ação principal à direita |
| Aviso curto | `showSfMessage` | no pé da tela, no lugar do anterior; pode ter um botão, como "Desfazer" |
| Chave | `SfToggle` | ligar e desligar uma opção |
| Ajuda | `SfHelpIcon` | interrogação ao lado do título; o toque mostra o texto |
| Chip informativo | `SfCountChip` | resumo curto, sem toque |
| Pílula | `SfPill` | quais quadros serão alterados: "Todos" ou "Quadro 4" |
| Chip de escolha | `SfChoiceChip` | uma opção entre várias; ✓ na escolhida |
| Ícone que troca de cor | `SfColorButton` | mostra a cor em uso, no ícone ou no fundo; cada toque passa para a próxima |
| Ferramenta com opção própria | `SfToolButton` | em uso, cresce, com fundo `toolSelected` e brilho; a opção sai de trás dela |
| Abas | `SfSegmentedTabs` | seções da mesma tela |
| Linha do tempo | `SfScrubBar` | arrastar troca de quadro |
| Painel inferior | `SfBottomPanel` | preso ao rodapé; a alça recolhe e abre |
| Tela sem conteúdo | `SfEmptyState` | uma frase curta e um botão |
| Fundo xadrez | `SfCheckerboard` | indica transparência |
| Marca d'água | `SfWatermark` | logo ao fundo, só na tela de importar |
| Campo de texto | `SfTextField` | borda `outline`; `primary` ao digitar |

Os ícones vêm do pacote `lucide_icons_flutter`.

### Estados

| Estado | Aparência |
| --- | --- |
| Normal | fundo `surfaceInput`, borda `outline`, texto `onSurface` |
| Selecionado | fundo `selected`, borda `primary`, texto `onSurface` |
| Não selecionado, em abas | sem fundo, texto `onSurfaceMuted` |
| Desabilitado | a mesma cor, com 50% de opacidade |

### Peças do editor

| Peça | Medida | Padrão |
| --- | --- | --- |
| Área da imagem | 165 de altura; até 72 em telas baixas | fundo xadrez, raio 8 |
| Miniatura de quadro | 52 × 66, com 8 entre elas | número no alto; segue os estados acima; segurar seleciona e abre duplicar e deletar |
| Botão reproduzir | 42 × 28 | estado selecionado |
| Botões anterior e próximo | 38 × 23 | estado normal |
| Fundo, contorno, repetição e velocidade | ícones de 15 | à direita, abaixo da reprodução; a pílula fica na mesma linha, à esquerda |
| Barra de velocidade | 200 de largura, de 25% a 200%, de 25 em 25 | abre abaixo do ícone; um toque fora fecha |
| Barra de abas | 42 de altura | fundo `divider`, presa ao rodapé |
| Painel inferior | largura do card | cantos superiores com raio 12; alça de 52 × 2 |

### O que cada aba altera

- **Mover:** só o quadro selecionado, sempre.
- **Alinhar:** todos os quadros ou só o selecionado. A pílula do card de reprodução alterna. As opções ficam centralizadas no painel.
- As abas Canvas, Cor e Fundo só aparecem quando forem construídas.

### Exportar e pré-visualizar

- O conteúdo fica alinhado ao topo; os botões, presos ao fundo e sempre visíveis.
- A pré-visualização mostra **só o que o formato gera**, sem abas: a animação em GIF, APNG e WebP; os quadros em sprite sheet e PNG (ZIP).
- As duas usam a velocidade e a repetição escolhidas no editor, sem repetir esses controles.
- O arquivo só é salvo em "Aprovar pré-visualização", que pergunta o nome em uma janela do app (`SfDialog`). O nome não aparece em Exportar, e a página de arquivos do Android só abre quando não há outro jeito.

### Recortar a imagem

- Os ícones de recorte e de borracha ficam lado a lado: no alto da prévia, em Importar, e abaixo dela, na grade. Cada um abre a sua tela, a mesma nos dois lugares.
- A tela mostra sempre a imagem original, com a área atual marcada. Bordas e cantos mudam o tamanho; o meio move a área.
- "Recortar" aplica e volta. A seta de voltar sai sem recortar. O ícone ao lado do tamanho seleciona a imagem inteira.
- Recortar procura a grade de novo e descarta os quadros já editados. Repetir o mesmo recorte não muda nada.

### Borracha

- Um dedo desenha; dois aproximam e movem a imagem. Aparece só a parte recortada.
- Abaixo da imagem: borracha (transparente) ou pincel (cor), e desfazer e refazer à direita, apagados quando não há o que fazer. Um traço novo descarta o que podia ser refeito. O pincel em uso cresce, e a cor sai de trás dele, para mostrar que é uma opção dele. Com a borracha, a cor não aparece.
- A cor começa na do canto da imagem e é trocada em um painel que sobe do rodapé: dez cores prontas, o círculo colorido, o conta-gotas e o código com OK.
- O círculo colorido abre, abaixo do código, a área de cor e a faixa de matizes. Uma cor pronta as fecha.
- Escolher uma cor vale na hora; o código digitado, só no OK. Fechar o painel mantém a cor.
- "Aplicar" salva e volta; a seta de voltar sai sem salvar. Os traços aplicados ainda podem ser desfeitos ao abrir de novo.
- Apagar não muda a grade ajustada à mão, mas descarta os quadros já editados.

### Tamanho da interface

Em Configurações, vai de 50% a 120% e amplia ou reduz o app inteiro (`InterfaceScale`). Nenhuma tela precisa tratar isso, mas todas devem caber em 320 de largura a 120%.

### Layout do editor

A tela tem duas áreas, que **nunca se sobrepõem**:

| Área | Conteúdo | Posição |
| --- | --- | --- |
| Superior | card de reprodução e card de miniaturas | alinhada ao topo, logo abaixo da barra superior |
| Inferior | painel da aba escolhida e barra de abas | alinhada ao fundo, logo acima da área do sistema |

- Trocar de aba muda só a altura do painel. A área superior não sai do lugar nem muda de tamanho.
- O painel tem a altura do seu conteúdo, até encostar na área superior, com `gapSm` entre elas. O espaço que sobrar fica vazio, entre as duas.
- Se o conteúdo não couber, ele **rola dentro do painel**. A barra de abas continua sempre visível.
- Em telas baixas, a área da imagem diminui antes que o painel fique pequeno demais para usar.

## Ícone do aplicativo

A asa de `assets/icon/spriteflow-app-icon-v2-night.png`, **transparente e vazada**: não acrescente fundo. É a mesma imagem do logo na barra superior. Os tamanhos do Android ficam em `code/android/app/src/main/res/mipmap-*/ic_launcher.png`.

## Navegação

- **Fluxo:** importar → grade → editor → exportar → pré-visualizar. A exportação vem **antes** da pré-visualização, que é onde o arquivo é aprovado e salvo.
- **Setas:** voltar (`‹`) e ir (`›`), nessa ordem, no canto superior direito, depois das ações.
- **Quando não há para onde ir, a seta não aparece.** Se o destino existe, mas a ação está indisponível no momento, ela aparece desabilitada.
- **Ir faz o mesmo que o botão principal** da tela.
- O voltar do Android faz o mesmo que a seta de voltar.

| Tela | Ações na barra |
| --- | --- |
| Importar e grade | configurações e idioma |
| Editor | configurações e baixar |
| Exportar e pré-visualizar | configurações |
| Configurações | idioma |
| Recortar e borracha | nenhuma |

## A ajustar

Diferenças conhecidas entre o app e as imagens. Remova da lista ao corrigir.

- [ ] O chip da grade ocupa a linha inteira; deveria ter a largura do texto (≈ 170).
- [ ] O chip usa `accentChip` sem borda e raio 6; nas imagens, usa as cores de item selecionado e pontas redondas.
- [ ] Falta, abaixo da prévia da grade, o ícone de girar.
