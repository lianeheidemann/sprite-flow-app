import 'package:flutter_test/flutter_test.dart';
import 'package:spriteflow/core/imaging/pixels.dart';
import 'package:spriteflow/features/import/domain/crop_area.dart';

const _area = (left: 20, top: 10, width: 40, height: 30);

PixelRect _drag(
  CropGrip horizontal,
  CropGrip vertical,
  int dx,
  int dy, {
  PixelRect area = _area,
  PixelSize bounds = (width: 100, height: 60),
}) => dragCrop(
  area,
  horizontal: horizontal,
  vertical: vertical,
  dx: dx,
  dy: dy,
  bounds: bounds,
);

void main() {
  test('cada borda se move sozinha', () {
    expect(_drag(CropGrip.start, CropGrip.none, 5, 9), (
      left: 25,
      top: 10,
      width: 35,
      height: 30,
    ));
    expect(_drag(CropGrip.none, CropGrip.end, 9, 5), (
      left: 20,
      top: 10,
      width: 40,
      height: 35,
    ));
  });

  test('a área não sai da imagem', () {
    expect(_drag(CropGrip.start, CropGrip.end, -99, 99), (
      left: 0,
      top: 10,
      width: 60,
      height: 50,
    ));
    expect(_drag(CropGrip.move, CropGrip.move, 99, -99), (
      left: 60,
      top: 0,
      width: 40,
      height: 30,
    ));
  });

  test('as bordas não se cruzam', () {
    final small = _drag(CropGrip.start, CropGrip.end, 99, -99);
    expect(small, (left: 52, top: 10, width: 8, height: 8));
  });

  test('uma imagem menor que o mínimo fica inteira', () {
    const whole = (left: 0, top: 0, width: 4, height: 4);
    for (final grip in CropGrip.values) {
      final area = _drag(
        grip,
        grip,
        3,
        -3,
        area: whole,
        bounds: (width: 4, height: 4),
      );
      expect(area, whole, reason: grip.name);
    }
  });
}
