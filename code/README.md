# Código do SpriteFlow

![Flutter 3.47.6](https://img.shields.io/badge/Flutter-3.47.6-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart 3.13.5](https://img.shields.io/badge/Dart-3.13.5-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Android Platform](https://img.shields.io/badge/Android-Platform-3DDC84?style=for-the-badge&logo=android&logoColor=white)
![Riverpod 3.4](https://img.shields.io/badge/Riverpod-3.4-2D6CDF?style=for-the-badge)
![go_router 18](https://img.shields.io/badge/go__router-18-6D4AFF?style=for-the-badge)
![image 4](https://img.shields.io/badge/image-4-F57C00?style=for-the-badge)

Projeto Flutter do aplicativo. Todos os comandos deste arquivo rodam dentro da pasta `code`.

## Rodar

Requer Flutter **3.47.6**, a mesma versão do CI.

```bash
flutter pub get
flutter run
```

## Como funciona

1. **Importar:** o usuário escolhe um PNG ou JPG, guardado sem alterações. O JPG não tem transparência, então a cor do canto superior esquerdo conta como fundo.
2. **Grade:** o app detecta colunas, linhas, margens e espaçamentos pelos vãos entre os sprites. Quando eles se invadem, usa o formato de cada um. O usuário pode ajustar tudo à mão e escolher a cor das linhas e a do fundo da prévia, que não vai para os quadros.
3. **Recorte:** ao tocar em "Editar frames", cada quadro vira um PNG com a transparência preservada. Se algum sprite passa da sua célula, o quadro ganha uma folga e leva só o sprite dela, sem pedaços dos vizinhos.
4. **Editar:** o usuário reproduz a animação, muda a ordem dos quadros, move cada um e alinha todos pelos pixels visíveis. Os ajustes ficam separados do recorte, que nunca muda.
5. **Exportar:** o usuário escolhe formato, escala e nome. O arquivo é gerado enquanto ele confere a pré-visualização, e salvo quando ele aprova.
6. **Configurações:** o tamanho da interface vale para o app inteiro e continua guardado depois de fechar, assim como as cores escolhidas na grade. O idioma, trocado no ícone de globo, ainda não: o app sempre abre em português.

## Estrutura

```text
lib/
├── app.dart   configuração geral do app
├── core/      tema, rotas, textos e componentes visuais (prefixo Sf)
└── features/  uma pasta por etapa: import, grid, editor, export e settings
test/          testes automáticos
tool/          geração das capturas de tela
```

A pré-visualização fica em `export`, junto da tela de exportar.

Cada tela é separada em até três camadas:

| Camada | Responsabilidade | Exemplo em `grid` |
| --- | --- | --- |
| `domain` | regras, sem depender da interface | `grid_detector.dart` detecta a grade; `sprite_cut.dart` separa cada sprite |
| `data` | arquivos e imagens | `image_sprite_slicer.dart` recorta a folha |
| `presentation` | telas e estado | `grid_controller.dart` guarda os ajustes da grade |

**Principais pacotes:** Riverpod (estado), `go_router` (navegação), `image` (recorte e exportação), `archive` (ZIP), `file_picker` (abrir e salvar arquivos) e `shared_preferences` (preferências).

## Antes de enviar

```bash
dart format lib test tool
flutter analyze
flutter test
```

Se alterou os textos em `lib/core/l10n/*.arb`, rode também `flutter gen-l10n` e inclua os arquivos gerados no commit.

## Imagens das telas

| Comando | O que faz |
| --- | --- |
| `flutter test tool/screenshots --update-goldens` | atualiza as capturas do README principal. Rode quando mudar uma tela |
| `flutter test test/render_screens.dart` | compara as telas com as imagens de `test/goldens/` |

As imagens de `test/goldens/` são geradas no Windows e podem acusar diferença em outros sistemas. Por isso essa comparação fica fora do CI. Elas estão **desatualizadas**: são de antes do editor, da exportação e das configurações. Para refazê-las, acrescente `--update-goldens`, no Windows.

## Assinatura local

Para assinar com a sua chave, coloque o `.jks` em `android/app/` e crie `android/key.properties`, que o git ignora:

```properties
storeFile=upload-keystore.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

Sem esse arquivo, o app usa a chave de testes do repositório (`android/app/test-signing.jks`).
