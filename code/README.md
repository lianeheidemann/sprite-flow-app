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

1. **Importar:** o usuário escolhe um PNG ou JPG, guardado sem alterações. O JPG não tem transparência, então a cor do canto superior esquerdo conta como fundo. Aqui e na grade, dá para recortar a imagem e apagar ou pintar partes dela. A original fica guardada, com a área do recorte e os traços da borracha à parte, para refazer ou desfazer cada um. Uma folha de fundo sólido com partes apagadas continua usando a cor do fundo.
2. **Grade:** o app detecta colunas, linhas, margens e espaçamentos pelos vãos entre os sprites. Quando eles se invadem, usa o formato de cada um. O usuário pode ajustar tudo à mão e escolher a cor das linhas e a do fundo da prévia, que não vai para os quadros.
3. **Recorte:** ao tocar em "Editar frames", cada quadro vira um PNG com a transparência preservada. Se algum sprite passa da sua célula, o quadro ganha uma folga e leva só o sprite dela, sem pedaços dos vizinhos.
4. **Editar:** o usuário reproduz a animação, muda a ordem dos quadros, move cada um e alinha todos pelos pixels visíveis. Os ajustes ficam separados do recorte, que nunca muda.
5. **Exportar:** o usuário escolhe formato e escala. O arquivo é gerado enquanto ele confere a pré-visualização. Ao aprovar, ele dá o nome, e o app salva em `Pictures/SpriteFlow` ou, no caso do ZIP, em `Download/SpriteFlow`. Quem grava é o `MediaSaver.kt`; antes do Android 10, abre a página de arquivos do sistema.
6. **Configurações:** o tamanho da interface vale para o app inteiro e continua guardado depois de fechar, assim como as cores escolhidas na grade. O idioma, trocado no ícone de globo, ainda não: o app sempre abre em português.

## Estrutura

```text
lib/
├── main.dart
├── app/       o app e a tabela de rotas, a única parte que conhece todas as telas
├── core/      o que serve a qualquer tela
│   ├── imaging/      medidas e pixels
│   ├── l10n/         textos
│   ├── navigation/   endereços das telas e a ação de voltar
│   ├── preferences/  escolhas que continuam guardadas
│   ├── theme/        cores, fontes, medidas e tamanho da interface
│   └── widgets/      componentes visuais (prefixo Sf)
└── features/  uma pasta por etapa: import, grid, editor, export e settings
test/          testes automáticos, nas mesmas pastas de lib/
tool/          geração das capturas de tela
```

A pré-visualização fica em `export`, junto da tela de exportar.

Cada etapa é separada em até três camadas:

| Camada | Responsabilidade | Exemplo em `grid` |
| --- | --- | --- |
| `domain` | regras, sem depender da interface | `grid_detector.dart` detecta a grade; `sprite_cut.dart` separa cada sprite |
| `data` | arquivos e imagens | `image_sprite_slicer.dart` recorta a folha |
| `presentation` | a tela, `controllers/` com o estado e `widgets/` com as partes da tela | `grid_page.dart`, `grid_controller.dart` e `adjust_card.dart` |

### Dependências

1. `core` não importa `features` nem `app`.
2. Uma etapa só usa as anteriores: importar ← grade ← editor ← exportar.
3. De fora, uma etapa é usada só pelo arquivo público dela, como `grid.dart`. O `domain` e o `data` usam a versão sem telas, como `grid_domain.dart`.
4. `domain` não importa telas, Riverpod nem `data`.

`test/architecture_test.dart` falha quando uma dessas regras é quebrada.

### Onde mudar

| Para | Mexa em |
| --- | --- |
| criar um formato de exportação | um arquivo em `export/data/encoders/`, uma linha em `animation_exporter.dart` e o nome em `ExportFormat` |
| guardar uma escolha nova | uma classe com base em `SavedChoice`, ou um `CyclingChoice`. Não mude a chave das que já existem: apagaria a escolha de quem atualiza o app |
| criar uma tela | `AppRoute` e a tabela em `app/app_router.dart` |
| usar um texto em mais de uma tela | os `.arb`, com o prefixo `common` |

Nomes no código ficam em inglês; comentários e nomes dos testes, em português.

**Principais pacotes:** Riverpod (estado), `go_router` (navegação), `image` (recorte e exportação), `archive` (ZIP), `file_picker` (abrir e salvar arquivos) e `shared_preferences` (preferências).

## Antes de enviar

```bash
dart format lib test tool
flutter analyze
flutter test
```

Se alterou os textos em `lib/core/l10n/*.arb`, rode também `flutter gen-l10n` e inclua os arquivos gerados no commit.

## Imagens das telas

`flutter test tool/screenshots --update-goldens` atualiza as capturas do README principal. Rode quando mudar uma tela.

Sem `--update-goldens`, o comando só compara. É um jeito de confirmar que uma reorganização não mudou a aparência. Ele fica fora do CI, porque a imagem pode variar entre computadores.

## Assinatura local

Para assinar com a sua chave, coloque o `.jks` em `android/app/` e crie `android/key.properties`, que o git ignora:

```properties
storeFile=upload-keystore.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

Sem esse arquivo, o app usa a chave de testes do repositório (`android/app/test-signing.jks`).
