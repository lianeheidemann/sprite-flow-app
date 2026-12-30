import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spriteflow/features/export/data/file_saver.dart';
import 'package:spriteflow/features/export/domain/export_settings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('spriteflow/media');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('manda o arquivo ao Android e devolve a pasta', () async {
    MethodCall? sent;
    messenger.setMockMethodCallHandler(channel, (call) async {
      sent = call;
      return 'Pictures/SpriteFlow';
    });
    final bytes = Uint8List.fromList([1, 2, 3]);
    final saved = await saveFile('gato.webp', ExportFormat.webp, bytes);
    expect(saved, (folder: 'Pictures/SpriteFlow'));
    expect(sent!.method, 'save');
    expect(sent!.arguments, {
      'name': 'gato.webp',
      'mimeType': 'image/webp',
      'bytes': bytes,
    });
  });

  test('uma falha ao gravar chega a quem chamou', () async {
    messenger.setMockMethodCallHandler(
      channel,
      (_) async => throw PlatformException(code: 'save_failed'),
    );
    await expectLater(
      saveFile('gato.gif', ExportFormat.gif, Uint8List(1)),
      throwsA(isA<PlatformException>()),
    );
  });
}
