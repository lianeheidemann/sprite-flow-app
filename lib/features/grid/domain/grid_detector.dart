import 'package:flutter/foundation.dart';

import 'slice_spec.dart';

/// Pixels crus da folha, em RGBA, prontos para cruzar a fronteira do isolate.
typedef SheetPixels = ({Uint8List rgba, int width, int height});

/// Detecta a grade pelas calhas entre os quadros.
///
/// Projeta a folha nos dois eixos e procura faixas inteiramente de fundo. O
/// "fundo" é a transparência quando a imagem tem canal alfa util, ou a cor
/// amostrada dos cantos quando ela é opaca — sprite sheets costumam vir das
/// duas formas.
///
/// Devolve `null` quando não dá para confiar no resultado: aí a tela mantém o
/// que o usuário já tinha posto nos contadores.
Future<SliceSpec?> detectGrid(SheetPixels sheet) =>
    compute(detectGridSync, sheet);

/// Versão síncrona, exposta para os testes. Em produção use [detectGrid], que
/// manda isto para fora da thread da UI.
@visibleForTesting
SliceSpec? detectGridSync(SheetPixels sheet) {
  final (:rgba, :width, :height) = sheet;
  if (width <= 0 || height <= 0 || rgba.length < width * height * 4) return null;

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

  final eixoX = _analisarEixo(colunaVazia);
  final eixoY = _analisarEixo(linhaVazia);
  if (eixoX == null || eixoY == null) return null;

  // A margem é o que as quatro bordas têm em comum; o resto vira ajuste do
  // lado correspondente.
  final margem = [
    eixoX.inicio,
    eixoX.fim,
    eixoY.inicio,
    eixoY.fim,
  ].reduce((a, b) => a < b ? a : b);

  final espacamentos = [...eixoX.calhasInternas, ...eixoY.calhasInternas];
  final espacamento = espacamentos.isEmpty
      ? 0
      : espacamentos.reduce((a, b) => a < b ? a : b);

  final spec = SliceSpec(
    columns: eixoX.faixas,
    rows: eixoY.faixas,
    margin: margem,
    spacing: espacamento,
    insetLeft: eixoX.inicio - margem,
    insetRight: eixoX.fim - margem,
    insetTop: eixoY.inicio - margem,
    insetBottom: eixoY.fim - margem,
  );

  return spec.fitsIn(width, height) ? spec : null;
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
    if (cor == null) return rgba[i + 3] < _toleranciaAlfa;
    if (rgba[i + 3] < _toleranciaAlfa) return true; // transparente também é fundo
    return (rgba[i] - cor.$1).abs() <= _toleranciaCor &&
        (rgba[i + 1] - cor.$2).abs() <= _toleranciaCor &&
        (rgba[i + 2] - cor.$3).abs() <= _toleranciaCor;
  }
}

/// Decide o que é fundo: transparência, ou a cor que os quatro cantos
/// concordam em ter.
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

/// O que um eixo revela: quantas faixas de conteúdo, as calhas da borda e as
/// calhas entre faixas.
typedef _Eixo = ({int faixas, int inicio, int fim, List<int> calhasInternas});

_Eixo? _analisarEixo(List<bool> vazio) {
  final n = vazio.length;

  var inicio = 0;
  while (inicio < n && vazio[inicio]) {
    inicio++;
  }
  if (inicio == n) return null; // tudo fundo: não há o que recortar

  var fim = 0;
  while (fim < n && vazio[n - 1 - fim]) {
    fim++;
  }

  var faixas = 0;
  final calhasInternas = <int>[];
  var i = inicio;
  while (i < n - fim) {
    // faixa de conteúdo
    while (i < n - fim && !vazio[i]) {
      i++;
    }
    faixas++;
    // calha que a segue, se ainda estiver dentro da área útil
    var calha = 0;
    while (i < n - fim && vazio[i]) {
      i++;
      calha++;
    }
    if (calha > 0) calhasInternas.add(calha);
  }

  return (faixas: faixas, inicio: inicio, fim: fim, calhasInternas: calhasInternas);
}
