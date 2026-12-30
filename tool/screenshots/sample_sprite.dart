import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

/// Sprite sheet de exemplo para os prints: um morcego batendo as asas,
/// 4 colunas × 2 linhas de quadros 96 × 96, fundo transparente.
Future<Uint8List> buildSampleSpriteSheet() async {
  const quadro = 96;
  const colunas = 4;
  const linhas = 2;
  final gravador = ui.PictureRecorder();
  final canvas = ui.Canvas(gravador);

  for (var i = 0; i < colunas * linhas; i++) {
    // Asas sobem e descem ao longo dos 8 quadros.
    final batida = math.sin(i / (colunas * linhas) * 2 * math.pi);
    _desenharMorcego(
      canvas,
      ui.Offset(
        (i % colunas) * quadro + quadro / 2,
        (i ~/ colunas) * quadro + quadro / 2 + 6,
      ),
      batida,
    );
  }

  final desenho = gravador.endRecording();
  final imagem = await desenho.toImage(quadro * colunas, quadro * linhas);
  final dados = await imagem.toByteData(format: ui.ImageByteFormat.png);
  imagem.dispose();
  desenho.dispose();
  return dados!.buffer.asUint8List();
}

// Sem antialias, para manter a cara de pixel art.
ui.Paint _tinta(int cor) => ui.Paint()
  ..color = ui.Color(cor)
  ..isAntiAlias = false;

final _corpo = _tinta(0xFF3B82F6);
final _asa = _tinta(0xFF2563EB);
final _contorno = _tinta(0xFF93C5FD);
final _branco = _tinta(0xFFFFFFFF);
final _pupila = _tinta(0xFF0F172A);

void _desenharMorcego(ui.Canvas canvas, ui.Offset centro, double batida) {
  canvas
    ..save()
    ..translate(centro.dx, centro.dy);

  void poligono(List<ui.Offset> pontos, ui.Paint tinta) =>
      canvas.drawPath(ui.Path()..addPolygon(pontos, true), tinta);

  for (final lado in [-1.0, 1.0]) {
    final asa = [
      ui.Offset(lado * 10, -6),
      ui.Offset(lado * 44, (-8 - batida * 22).roundToDouble()),
      ui.Offset(lado * 38, 6),
      ui.Offset(lado * 26, 2),
      ui.Offset(lado * 18, 10),
    ];
    poligono(asa, _contorno);
    poligono([for (final p in asa) p.scale(0.88, 0.82)], _asa);
    // Orelhas.
    poligono([
      ui.Offset(lado * 6, -14),
      ui.Offset(lado * 14, -30),
      ui.Offset(lado * 16, -10),
    ], _contorno);
  }
  canvas
    ..drawCircle(ui.Offset.zero, 19, _contorno)
    ..drawCircle(ui.Offset.zero, 16, _corpo);
  for (final lado in [-1.0, 1.0]) {
    canvas
      ..drawCircle(ui.Offset(lado * 6, -3), 4, _branco)
      ..drawCircle(ui.Offset(lado * 6, -2), 2, _pupila);
  }
  canvas.restore();
}
