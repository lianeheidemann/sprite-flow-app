<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/icon/spriteflow-app-icon-v2-night.png">
  <source media="(prefers-color-scheme: light)" srcset="assets/icon/spriteflow-app-icon-v2-light.png">
  <img src="assets/icon/spriteflow-app-icon-v2-light.png" alt="Ícone do SpriteFlow" width="128">
</picture>

# SpriteFlow (Versão Beta)

[![Release (develop)](https://github.com/lianeheidemann/sprite-flow-app/actions/workflows/release.yml/badge.svg?branch=develop)](https://github.com/lianeheidemann/sprite-flow-app/actions/workflows/release.yml?query=branch%3Adevelop)
[![CI](https://github.com/lianeheidemann/sprite-flow-app/actions/workflows/ci.yml/badge.svg)](https://github.com/lianeheidemann/sprite-flow-app/actions/workflows/ci.yml)

<img width="300" alt="1000486232" src="https://github.com/user-attachments/assets/98afeb3a-2e6d-4851-89dc-ed4554b02a8b" />

Aplicativo Android para transformar sprite sheets em animações e visualizar o resultado antes de usá-las em jogos ou outros projetos. Importe uma imagem, organize os quadros, ajuste a reprodução e exporte a animação.

Para instalar, baixe o APK mais recente em [Releases](https://github.com/lianeheidemann/sprite-flow-app/releases).

Design: [SpriteFlow UI Editável, no Figma](https://www.figma.com/design/d3fjN04qLjZZJda3atwFol/SpriteFlow-%E2%80%94-UI-Edit%C3%A1vel)



<p align="center">
  <img width="400" src="assets/interface/interface-animation-v1.webp" alt="Demonstração animada da interface do SpriteFlow">
</p>

</div>

<h2 align="center">O que o app faz</h2>

<table align="center">
  <thead>
    <tr>
      <th align="center">Etapa</th>
      <th align="center">Estado</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td align="center">Importar PNG ou JPG</td>
      <td align="center">pronto</td>
    </tr>
    <tr>
      <td align="center">Recortar, apagar e pintar a imagem original</td>
      <td align="center">pronto</td>
    </tr>
    <tr>
      <td align="center">Dividir em quadros, com grade automática ou manual</td>
      <td align="center">pronto</td>
    </tr>
    <tr>
      <td align="center">Editar: reproduzir, reordenar, mover e alinhar</td>
      <td align="center">pronto</td>
    </tr>
    <tr>
      <td align="center">Exportar em GIF, APNG, WebP, sprite sheet ou PNG (ZIP)</td>
      <td align="center">pronto</td>
    </tr>
    <tr>
      <td align="center">Pré-visualizar antes de salvar</td>
      <td align="center">pronto</td>
    </tr>
    <tr>
      <td align="center">Configurações: tamanho da interface</td>
      <td align="center">pronto</td>
    </tr>
  </tbody>
</table>

<h2 align="center">Interface</h2>

<table align="center">
  <thead>
    <tr>
      <th align="center">Importar</th>
      <th align="center">Prévia da sprite sheet</th>
      <th align="center">Grade</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td align="center"><img src="docs/screenshots/import.png" width="240" alt="Tela Importar, com o botão Adicionar imagem"></td>
      <td align="center"><img src="docs/screenshots/import_preview.png" width="240" alt="Tela Importar com a prévia da sprite sheet escolhida"></td>
      <td align="center"><img src="docs/screenshots/grid.png" width="240" alt="Tela da grade, com a sprite sheet dividida em 12 quadros"></td>
    </tr>
  </tbody>
</table>

<table align="center">
  <thead>
    <tr>
      <th align="center">Recortar</th>
      <th align="center">Borracha</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td align="center"><img src="docs/screenshots/crop.png" width="240" alt="Tela de recorte, com a área marcada sobre a sprite sheet"></td>
      <td align="center"><img src="docs/screenshots/eraser.png" width="240" alt="Borracha, com um traço transparente e outro pintado"></td>
    </tr>
  </tbody>
</table>

<table align="center">
  <thead>
    <tr>
      <th align="center">Editor: mover</th>
      <th align="center">Editor: alinhar</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td align="center"><img src="docs/screenshots/editor_move.png" width="240" alt="Editor com a prévia, as miniaturas e o painel Mover"></td>
      <td align="center"><img src="docs/screenshots/editor_align.png" width="240" alt="Editor com o painel Alinhar"></td>
    </tr>
  </tbody>
</table>

<table align="center">
  <thead>
    <tr>
      <th align="center">Exportar</th>
      <th align="center">Pré-visualizar</th>
      <th align="center">Configurações</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td align="center"><img src="docs/screenshots/export.png" width="240" alt="Tela Exportar, com formato, escala e nome do arquivo"></td>
      <td align="center"><img src="docs/screenshots/preview.png" width="240" alt="Pré-visualização com os 12 quadros, antes de salvar"></td>
      <td align="center"><img src="docs/screenshots/settings.png" width="240" alt="Configurações, com a barra do tamanho da interface"></td>
    </tr>
  </tbody>
</table>

<h2 align="center">Resultado</h2>

<p align="center">
  <img width="305" height="281" alt="Animação gerada a partir da sprite sheet" src="assets/sprites/sprite-1-result-svg-motion-gallery-v1.webp" />
</p>

