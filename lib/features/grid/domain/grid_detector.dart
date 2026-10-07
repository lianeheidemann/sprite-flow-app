import 'package:flutter/foundation.dart';

/// Pixels crus da folha, em RGBA, prontos para cruzar a fronteira do isolate.
typedef SheetPixels = ({Uint8List rgba, int width, int height});

/// Quantas colunas e linhas a folha aparenta ter.
typedef GridGuess = ({int columns, int rows});

/// Descobre quantas colunas e linhas a folha tem, pelas calhas entre os
/// quadros.
///
/// Projeta a folha nos dois eixos e conta as faixas de conteúdo separadas por
/// faixas inteiramente de fundo. O "fundo" é a transparência quando a imagem
/// tem canal alfa útil, ou a cor amostrada dos cantos quando ela é opaca —
/// sprite sheets vêm das duas formas.
///
/// Só colunas e linhas saem daqui, de propósito: margem, espaçamento e as
/// bordas continuam com o que o usuário pôs nos sliders da seção "Ajustar".
/// É o que o Figma sugere, e é o que faz uma folha de 296 x 200 em 4 x 4 dar
/// os 74 x 50 por quadro que o chip anuncia.
///
/// Devolve `null` quando não dá para confiar no resultado; aí a tela mantém os
/// contadores como estavam.
Future<GridGuess?> detectGrid(SheetPixels sheet) =>
    compute(detectGridSync, sheet);

/// Versão síncrona, para os testes. Em produção use [detectGrid], que manda
/// isto para fora da thread da UI.
@visibleForTesting
GridGuess? detectGridSync(SheetPixels sheet) {
  final (:rgba, :width, :height) = sheet;
  if (width <= 0 || height <= 0 || rgba.length < width * height * 4) {
    return null;
  }

  final fundo = _descobrirFundo(rgba, width, height);
  if (fundo == null) return null;

  final colunaVazia = List<bool>.filled(width, true);
  final linhaVazia = List<bool>.filled(height, true);

  for (var y = 0; y < height; y++) {
    final base = y * width * 4;
    for (var x = 0; x < width; x++) {
      if (fundo.ehFundo(rgba, base + x * 4)) continue;
      colunaVazia[x] = false;
      linhaVazia[y] = false;
    }
  }

  final columns = _contarFaixas(colunaVazia);
  final rows = _contarFaixas(linhaVazia);
  if (columns == null || rows == null) return null;

  return (columns: columns, rows: rows);
}

/// Como reconhecer um pixel de fundo.
class _Fundo {
  const _Fundo.transparente() : cor = null;
  const _Fundo.cor(this.cor);

  /// `null` quando o fundo é a transparência.
  final (int r, int g, int b)? cor;

  static const _toleranciaAlfa = 8;
  static const _toleranciaCor = 12;

  bool ehFundo(Uint8List rgba, int i) {
    final cor = this.cor;
    if (rgba[i + 3] < _toleranciaAlfa) return true;
    if (cor == null) return false;
    return (rgba[i] - cor.$1).abs() <= _toleranciaCor &&
        (rgba[i + 1] - cor.$2).abs() <= _toleranciaCor &&
        (rgba[i + 2] - cor.$3).abs() <= _toleranciaCor;
  }
}

/// Decide o que é fundo: transparência, ou a cor com que os quatro cantos
/// concordam.
_Fundo? _descobrirFundo(Uint8List rgba, int width, int height) {
  int indice(int x, int y) => (y * width + x) * 4;

  final cantos = [
    indice(0, 0),
    indice(width - 1, 0),
    indice(0, height - 1),
    indice(width - 1, height - 1),
  ];

  if (cantos.any((i) => rgba[i + 3] < _Fundo._toleranciaAlfa)) {
    return const _Fundo.transparente();
  }

  final primeiro = (rgba[cantos[0]], rgba[cantos[0] + 1], rgba[cantos[0] + 2]);
  for (final i in cantos.skip(1)) {
    if ((rgba[i] - primeiro.$1).abs() > _Fundo._toleranciaCor ||
        (rgba[i + 1] - primeiro.$2).abs() > _Fundo._toleranciaCor ||
        (rgba[i + 2] - primeiro.$3).abs() > _Fundo._toleranciaCor) {
      return null; // cantos discordam: não dá para chutar o fundo
    }
  }
  return _Fundo.cor(primeiro);
}

/// Conta faixas de conteúdo separadas por calhas de fundo.
/// `null` quando o eixo é todo fundo — não há o que recortar.
int? _contarFaixas(List<bool> vazio) {
  var faixas = 0;
  var dentro = false;
  for (final ehFundo in vazio) {
    if (ehFundo) {
      dentro = false;
    } else if (!dentro) {
      dentro = true;
      faixas++;
    }
  }
  return faixas == 0 ? null : faixas;
}
