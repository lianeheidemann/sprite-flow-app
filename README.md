<div align="center">

# SpriteFlow (Versão Beta)

[![Release](https://github.com/lianeheidemann/sprite-flow-app/actions/workflows/release.yml/badge.svg)](https://github.com/lianeheidemann/sprite-flow-app/actions/workflows/release.yml)
[![CI](https://github.com/lianeheidemann/sprite-flow-app/actions/workflows/ci.yml/badge.svg)](https://github.com/lianeheidemann/sprite-flow-app/actions/workflows/ci.yml)

<img width="300" alt="1000486232" src="https://github.com/user-attachments/assets/98afeb3a-2e6d-4851-89dc-ed4554b02a8b" />

App Flutter para Android que transforma sprite sheets em animações. Esta é a segunda versão, com interface nova, só no tema escuro, em português e inglês.

Para instalar, baixe o APK mais recente em [Releases](https://github.com/lianeheidemann/sprite-flow-app/releases).

Design: [SpriteFlow UI Editável, no Figma](https://www.figma.com/design/d3fjN04qLjZZJda3atwFol/SpriteFlow-%E2%80%94-UI-Edit%C3%A1vel)

</div>

## O que o app faz

| Etapa | Estado |
| --- | --- |
| Importar PNG ou JPG | pronto |
| Dividir em quadros, com grade automática ou manual | pronto |
| Editar: reproduzir, reordenar, mover e alinhar | pronto |
| Exportar em GIF, APNG, WebP, sprite sheet ou PNG (ZIP) | pronto |
| Pré-visualizar antes de salvar | pronto |
| Configurações: tamanho da interface | pronto |

## Interface

| Importar | Prévia da sprite sheet | Grade |
| :---: | :---: | :---: |
| <img src="docs/screenshots/import.png" width="240" alt="Tela Importar, com o botão Adicionar imagem"> | <img src="docs/screenshots/import_preview.png" width="240" alt="Tela Importar com a prévia da sprite sheet escolhida"> | <img src="docs/screenshots/grid.png" width="240" alt="Tela da grade, com a sprite sheet dividida em 12 quadros"> |

| Editor: mover | Editor: alinhar |
| :---: | :---: |
| <img src="docs/screenshots/editor_move.png" width="240" alt="Editor com a prévia, as miniaturas e o painel Mover"> | <img src="docs/screenshots/editor_align.png" width="240" alt="Editor com o painel Alinhar"> |

| Exportar | Pré-visualizar | Configurações |
| :---: | :---: | :---: |
| <img src="docs/screenshots/export.png" width="240" alt="Tela Exportar, com formato, escala e nome do arquivo"> | <img src="docs/screenshots/preview.png" width="240" alt="Pré-visualização com os 12 quadros, antes de salvar"> | <img src="docs/screenshots/settings.png" width="240" alt="Configurações, com a barra do tamanho da interface"> |

## Repositório

| Pasta | Conteúdo |
| --- | --- |
| [`code/`](code/README.md) | projeto Flutter: como rodar, estrutura e funcionamento |
| [`AGENTS.md`](AGENTS.md) | padrão visual das telas e regras para alterar o projeto |
| `assets/sprites/` | sprite sheets para testar o app |
| `assets/icon/` | ícones do aplicativo; o do Android usa `spriteflow-app-icon-v2-night.png`, sem fundo |
| `docs/screenshots/` | capturas usadas neste README |
| `docs/referencias/` | imagens que orientam o padrão visual |
| `.github/workflows/` | automações descritas abaixo |

## Automações

| Workflow | Quando roda | Resultado |
| --- | --- | --- |
| **CI** | push em qualquer branch e pull requests de forks | verifica formatação, análise, traduções e testes |
| **APK de teste** | push na `main`, ou manualmente | APK em *Artifacts*, por 30 dias |
| **Release** | tag `v*`, ou manualmente | repete a análise e os testes e publica APK e AAB em *Releases* |

Para publicar, abra *Actions → Release → Run workflow* e informe a versão **sem o "v"**, por exemplo `1.0.0`.

### Assinatura

Sem uma chave própria, os arquivos saem com a chave de testes do repositório: cada versão instala por cima da anterior, mas não serve para a Play Store. Para usar a sua:

1. Gere a chave e guarde uma cópia fora do repositório. Sem ela, não é possível atualizar o app na Play Store.

   ```bash
   keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. Cadastre em *Settings → Secrets and variables → Actions*:

   | Secret | Conteúdo |
   | --- | --- |
   | `ANDROID_KEYSTORE_BASE64` | saída de `base64 -w0 upload-keystore.jks` |
   | `ANDROID_KEY_ALIAS` | alias da chave (`upload`, no comando acima) |
   | `ANDROID_KEY_PASSWORD` | senha da chave |
   | `ANDROID_STORE_PASSWORD` | senha da keystore |
