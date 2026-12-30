// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppL10nPt extends AppL10n {
  AppL10nPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'SpriteFlow';

  @override
  String commonFileLabel(String name, int width, int height) {
    return '$name · $width × $height px';
  }

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonRetry => 'Tentar de novo';

  @override
  String get commonOk => 'OK';

  @override
  String get commonUndo => 'Desfazer';

  @override
  String commonPixels(int value) {
    return '$value px';
  }

  @override
  String commonFramesChip(int count, int width, int height) {
    return '$count quadros · $width × $height px cada';
  }

  @override
  String get commonSpacing => 'Espaçamento';

  @override
  String get commonRight => 'Direita';

  @override
  String get commonLeft => 'Esquerda';

  @override
  String get commonTop => 'Superior';

  @override
  String get commonBottom => 'Inferior';

  @override
  String get commonNoSheet => 'Importe uma sprite sheet primeiro';

  @override
  String get commonGoToImport => 'Ir para a importação';

  @override
  String commonPercent(int value) {
    return '$value%';
  }

  @override
  String get a11ySettings => 'Configurações';

  @override
  String get a11yLanguage => 'Idioma';

  @override
  String get a11yDownload => 'Baixar';

  @override
  String get a11yBack => 'Voltar para a tela anterior';

  @override
  String get a11yForward => 'Ir para a próxima tela';

  @override
  String get a11yPlay => 'Reproduzir';

  @override
  String get a11yPause => 'Pausar';

  @override
  String get a11yPreviousFrame => 'Quadro anterior';

  @override
  String get a11yNextFrame => 'Próximo quadro';

  @override
  String get a11yDarkBackground => 'Fundo escuro';

  @override
  String get a11yFrameBounds => 'Contorno do quadro';

  @override
  String get a11yLoop => 'Repetir';

  @override
  String a11ySpeed(int percent) {
    return 'Velocidade: $percent%';
  }

  @override
  String get a11yMoreFrames => 'Ver mais quadros';

  @override
  String get a11yDeleteFrame => 'Excluir quadro';

  @override
  String get a11yDuplicateFrame => 'Duplicar quadro';

  @override
  String get a11yMoveFrameBack => 'Mover para trás';

  @override
  String get a11yMoveFrameForward => 'Mover para a frente';

  @override
  String get a11yResetFrame => 'Desfazer ajustes do quadro';

  @override
  String get a11yHidePanel => 'Recolher painel';

  @override
  String get a11yShowPanel => 'Abrir painel';

  @override
  String get a11yAlignScope => 'Alinhar todos ou só um';

  @override
  String get a11yAlignLeft => 'Alinhar à esquerda';

  @override
  String get a11yAlignCenterX => 'Centralizar na horizontal';

  @override
  String get a11yAlignRight => 'Alinhar à direita';

  @override
  String get a11yAlignTop => 'Alinhar ao topo';

  @override
  String get a11yAlignCenterY => 'Centralizar na vertical';

  @override
  String get a11yAlignBottom => 'Alinhar à base';

  @override
  String get importAddImage => 'Adicionar imagem';

  @override
  String get importAddImageHint => 'PNG ou JPG';

  @override
  String get importChooseAnother => 'Escolher outro arquivo';

  @override
  String get importContinue => 'Continuar';

  @override
  String get importErrorNotAnImage => 'Não foi possível ler essa imagem';

  @override
  String get importErrorUnreadable => 'Não foi possível abrir o arquivo';

  @override
  String get importErrorUnknown => 'Algo deu errado na importação';

  @override
  String get cropOpen => 'Recortar imagem';

  @override
  String get cropApply => 'Recortar';

  @override
  String get cropReset => 'Imagem inteira';

  @override
  String cropSize(int width, int height) {
    return '$width × $height px';
  }

  @override
  String get cropFailed => 'Não foi possível recortar';

  @override
  String get eraserOpen => 'Apagar partes da imagem';

  @override
  String get eraserTransparent => 'Deixar transparente';

  @override
  String get eraserPaint => 'Pintar com uma cor';

  @override
  String get eraserPick => 'Pegar cor da imagem';

  @override
  String get eraserSize => 'Tamanho';

  @override
  String get eraserApply => 'Aplicar';

  @override
  String get eraserFailed => 'Não foi possível apagar';

  @override
  String get colorTitle => 'Cor do pincel';

  @override
  String get colorCode => 'Código da cor';

  @override
  String get colorHue => 'Matiz';

  @override
  String get colorSaturation => 'Saturação';

  @override
  String get colorBrightness => 'Brilho';

  @override
  String get colorCustom => 'Outra cor';

  @override
  String get gridAutoFit => 'Ajuste automático';

  @override
  String get gridColumns => 'Colunas';

  @override
  String get gridRows => 'Linhas';

  @override
  String get gridAdjust => 'Ajustar';

  @override
  String get gridMargin => 'Margem';

  @override
  String get gridEditFrames => 'Editar frames';

  @override
  String get gridDetecting => 'Procurando a grade...';

  @override
  String get gridDetectionFailed =>
      'Não foi possível detectar a grade. Ajuste colunas e linhas à mão.';

  @override
  String get gridDetectionLow =>
      'Detecção incerta: confira a grade na prévia e ajuste se precisar.';

  @override
  String get gridSpriteCut => 'Recorte por sprite';

  @override
  String get gridSpriteCutHint =>
      'Cada quadro fica com o seu sprite inteiro, sem pedaços dos vizinhos.';

  @override
  String get gridLinesWhite => 'Linhas brancas';

  @override
  String get gridLinesBlack => 'Linhas pretas';

  @override
  String get gridLinesRed => 'Linhas vermelhas';

  @override
  String get gridBackgroundStandard => 'Fundo padrão';

  @override
  String get gridBackgroundWhite => 'Fundo branco';

  @override
  String get gridBackgroundBlack => 'Fundo preto';

  @override
  String get editorMove => 'Mover';

  @override
  String get editorAlign => 'Alinhar';

  @override
  String get editorSpeed => 'Velocidade';

  @override
  String get editorPositionX => 'Posição X';

  @override
  String get editorPositionY => 'Posição Y';

  @override
  String editorFrame(int number) {
    return 'Quadro $number';
  }

  @override
  String editorFrameOf(int number, int count) {
    return 'Quadro $number de $count';
  }

  @override
  String get editorAll => 'Todos';

  @override
  String get editorFrameDeleted => 'Quadro excluído';

  @override
  String get editorDuplicate => 'Duplicar';

  @override
  String get editorDelete => 'Deletar';

  @override
  String get editorNoFrames => 'Defina a grade primeiro';

  @override
  String get editorGoToGrid => 'Ir para a grade';

  @override
  String get exportCanvas => 'Canvas';

  @override
  String get exportAnimation => 'Animação';

  @override
  String get exportFrames => 'Quadros';

  @override
  String exportPixels(int width, int height) {
    return '$width × $height px';
  }

  @override
  String exportFps(int fps) {
    return '$fps FPS';
  }

  @override
  String exportFpsLoop(int fps) {
    return '$fps FPS · loop';
  }

  @override
  String exportFramesDuration(int count, String seconds) {
    return '$count · $seconds s';
  }

  @override
  String get exportFormat => 'Formato';

  @override
  String get exportFormatGif => 'GIF';

  @override
  String get exportFormatApng => 'APNG';

  @override
  String get exportFormatSheet => 'Sprite sheet';

  @override
  String get exportFormatZip => 'PNG (ZIP)';

  @override
  String get exportFormatWebp => 'WebP';

  @override
  String get exportScale => 'Escala de saída';

  @override
  String get exportCustom => 'Custom';

  @override
  String get exportWidth => 'Largura';

  @override
  String get exportPx => 'px';

  @override
  String exportFinalSize(int width, int height) {
    return 'Saída final: $width × $height px';
  }

  @override
  String get exportFileName => 'Nome do arquivo';

  @override
  String get exportSave => 'Salvar';

  @override
  String get exportSaved => 'Arquivo salvo';

  @override
  String exportSavedIn(String folder) {
    return 'Salvo em $folder';
  }

  @override
  String get exportSaveFailed => 'Não foi possível salvar';

  @override
  String get previewPreparing => 'Preparando…';

  @override
  String get previewApprove => 'Aprovar pré-visualização';

  @override
  String get previewFailed => 'Não foi possível gerar o arquivo';

  @override
  String get previewBack => 'Voltar';

  @override
  String get settingsInterfaceSize => 'Tamanho da interface';
}
