# SpriteFlow

App Flutter (Android/iOS) que importa uma sprite sheet, fatia em quadros, permite editar e exporta como animação.

Design: [Figma — SpriteFlow UI Editável](https://www.figma.com/design/d3fjN04qLjZZJda3atwFol/SpriteFlow-%E2%80%94-UI-Edit%C3%A1vel)

## Interface

| Importar | Prévia da sprite sheet | Grade |
| :---: | :---: | :---: |
| <img src="docs/screenshots/import.png" width="240" alt="Tela Importar, com o botão Adicionar imagem"> | <img src="docs/screenshots/import_preview.png" width="240" alt="Tela Importar com a prévia da sprite sheet escolhida"> | <img src="docs/screenshots/grid.png" width="240" alt="Tela da grade, com a sprite sheet dividida em 8 quadros"> |

As telas de edição, exportação e configurações ainda estão em construção.

## Rodando

```bash
flutter pub get
flutter run
```

Requer Flutter **3.47.6** (a mesma versão usada no CI).

## Verificação

| Comando | O que faz |
| --- | --- |
| `flutter analyze` | análise estática |
| `flutter test` | testes de widget |
| `dart format lib test` | formatação — o CI reprova se houver diferença |
| `flutter test test/render_screens.dart` | compara os renders das telas com os goldens |
| `flutter test test/render_screens.dart --update-goldens` | regera os goldens |
| `flutter test tool/screenshots --update-goldens` | regera as capturas deste README |

Os goldens vivem em `test/goldens/` e servem para conferir fidelidade ao Figma. Como dependem da rasterização da plataforma e são gerados no Windows, o arquivo `test/render_screens.dart` **não** tem sufixo `_test` — assim fica fora do `flutter test` padrão e do CI, e só roda quando você pede.

## Workflows

| Workflow | Quando roda | O que entrega |
| --- | --- | --- |
| **CI** | push em qualquer branch; PR vindo de fork | formatação, `flutter analyze`, checagem de l10n e testes |
| **APK de teste** | botão *Run workflow* (escolha a branch); push em `main` | APK anexado como artefato da execução, por 30 dias |
| **Release** | tag `v1.2.3`; ou botão *Run workflow* informando a versão | APK + AAB publicados numa GitHub Release |

PR de branch do próprio repositório não roda o CI duas vezes: o evento de push já cobriu.

### Assinatura do Release

Sem secrets configurados, o Release gera artefatos assinados com a **chave de debug** — bons para sideload, inúteis para a Play Store. O workflow avisa disso no corpo da release e no resumo da execução.

Para assinar de verdade, gere a keystore uma vez:

```bash
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

E cadastre em *Settings → Secrets and variables → Actions*:

| Secret | Conteúdo |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | saída de `base64 -w0 upload-keystore.jks` |
| `ANDROID_KEY_ALIAS` | o alias usado acima (ex.: `upload`) |
| `ANDROID_KEY_PASSWORD` | senha da chave |
| `ANDROID_STORE_PASSWORD` | senha da keystore |

Guarde o `.jks` fora do repositório: perder essa chave significa não conseguir mais atualizar o app na Play Store.

Para assinar em builds locais, coloque o `.jks` em `android/app/` e crie `android/key.properties` (já ignorado pelo git):

```properties
storeFile=upload-keystore.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

O `android/app/build.gradle.kts` usa esse arquivo quando ele existe e cai na chave de debug quando não existe.

## Estrutura

```
lib/
  core/      tema, componentes base, rotas, localização
  features/  import, grid, editor, export, settings — cada um com data/domain/presentation
```
