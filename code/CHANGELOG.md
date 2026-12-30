# Histórico de mudanças

O que muda para quem usa o app, da versão mais nova para a mais antiga. O formato segue o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/), e os números, o [versionamento semântico](https://semver.org/lang/pt-BR/).

## [2.4.0] - Não publicada

### Adicionado

- Na borracha, um botão de refazer, ao lado do desfazer.

### Alterado

- Na borracha, o pincel em uso fica maior, e a cor aparece ligada a ele.

## [2.3.1] - 2026-12-30

### Corrigido

- O painel "Cor do pincel" não fica mais embaixo dos botões do Android.

## [2.3.0] - 2026-12-30

### Adicionado

- Recorte da imagem original, pelo ícone em Importar e na grade. Dá para refazer ou desfazer a qualquer momento.
- Borracha, ao lado do recorte: deixa partes da imagem transparentes ou pinta com uma cor da paleta, da imagem ou do código digitado. Dois dedos aproximam a imagem.
- No editor, segurar um quadro abre as opções de duplicar e deletar.

### Corrigido

- O ajuste automático acha todos os quadros quando a largura da folha não é um múltiplo exato deles. Uma folha com 12 personagens em 800 px virava 2 quadros.

## [2.2.0] - 2026-12-30

### Alterado

- O nome embaixo do ícone do app é SpriteFlow, com maiúsculas.
- Ao salvar, uma janela pergunta o nome, e o arquivo vai direto para a galeria (`Pictures/SpriteFlow`) ou, no caso do ZIP, para `Download/SpriteFlow`. Antes do Android 10, a página de arquivos continua aparecendo depois do nome.
- O ícone de velocidade abre uma barra, de 25% a 200%, em vez de trocar a cada toque.
- No editor, os ícones de fundo, contorno, repetição e velocidade ficam abaixo da reprodução, à direita, e a pílula com o quadro, à esquerda.

## [2.1.0] - 2026-12-30

### Alterado

- A pré-visualização mostra só o que o formato gera: a animação em GIF, APNG e WebP; os quadros em sprite sheet e PNG (ZIP).
- O código foi reorganizado, sem mudar as outras telas nem as funções.

## [2.0.2] - 2026-12-30

### Adicionado

- Ícone que troca a cor das linhas da grade: branco, preto e vermelho.
- Ícone que troca a cor do fundo da grade, em folhas com transparência: padrão, branco e preto.

### Alterado

- As opções de alinhar ficam centralizadas no painel.

## [2.0.0] - 2026-12-30

### Removido

- Modo claro: o app tem só o tema escuro.

## [0.1.9] - 2026-12-30

### Adicionado

- Exportação em GIF, APNG, WebP, sprite sheet e PNG (ZIP).
- Pré-visualização antes de salvar o arquivo.
- Tamanho da interface, em Configurações.
- Importação de imagens JPG.
- Novo ícone do aplicativo.

### Alterado

- A explicação do recorte por sprite fica em um ícone de ajuda.

### Removido

- Nome do arquivo e botões das bordas na tela da grade.

## [0.1.8] - 2026-12-30

### Adicionado

- Editor, com reprodução, mover e alinhar.
- Recorte por sprite, para sprites que se invadem.

### Corrigido

- "Espaçamento" abre o vão entre os quadros.
- Voltar da grade sem mudá-la mantém as edições.
- A prévia da grade tem cantos retos.

## [0.1.7] - 2026-12-30

### Alterado

- Os APKs usam uma chave fixa de testes e podem ser instalados por cima da versão anterior.

### Removido

- Ícone de compartilhar.

## [0.1.6] - 2026-12-30

### Adicionado

- Setas de voltar e ir no canto superior direito.

## [0.1.5] - 2026-12-30

### Adicionado

- Primeira versão: importar a sprite sheet, detectar a grade e recortar os quadros.

[2.4.0]: https://github.com/lianeheidemann/sprite-flow-app/compare/v2.3.1...develop
[2.3.1]: https://github.com/lianeheidemann/sprite-flow-app/compare/v2.3.0...v2.3.1
[2.3.0]: https://github.com/lianeheidemann/sprite-flow-app/compare/v2.2.0...v2.3.0
[2.2.0]: https://github.com/lianeheidemann/sprite-flow-app/releases/tag/v2.2.0
[2.1.0]: https://github.com/lianeheidemann/sprite-flow-app/releases/tag/v2.1.0
[2.0.2]: https://github.com/lianeheidemann/sprite-flow-app/releases/tag/v2.0.2
[2.0.0]: https://github.com/lianeheidemann/sprite-flow-app/releases/tag/v2.0.0
[0.1.9]: https://github.com/lianeheidemann/sprite-flow-app/releases/tag/v0.1.9
[0.1.8]: https://github.com/lianeheidemann/sprite-flow-app/releases/tag/v0.1.8
[0.1.7]: https://github.com/lianeheidemann/sprite-flow-app/releases/tag/v0.1.7
[0.1.6]: https://github.com/lianeheidemann/sprite-flow-app/releases/tag/v0.1.6
[0.1.5]: https://github.com/lianeheidemann/sprite-flow-app/releases/tag/v0.1.5
