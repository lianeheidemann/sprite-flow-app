import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Decodifica um PNG ou JPG em Dart puro, preservando o canal alfa. Devolve
/// `null` quando o arquivo não é legível. Pesado: rode em isolate.
img.Image? decodeSheet(Uint8List bytes) {
  try {
    // Pela assinatura, não pela extensão, que pode estar errada.
    // No PNG, só o primeiro quadro: num APNG, os demais não são da folha.
    return img.JpegDecoder().isValidFile(bytes)
        ? img.decodeJpg(bytes)
        : img.decodePng(bytes, frame: 0);
  } on Object {
    // Arquivo corrompido: o decoder pode lançar em vez de devolver null.
    return null;
  }
}
