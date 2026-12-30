import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// As etapas na ordem do fluxo. Cada uma só conhece as anteriores.
const _stages = ['import', 'grid', 'editor', 'export'];

final _import = RegExp(
  r'''^(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);

/// Problemas de [imported] em [file], os dois com caminho a partir de `lib/`.
/// `null` quando está tudo certo.
String? problemOf(String file, String imported) {
  final from = file.split('/');
  final to = imported.split('/');

  if (from.first == 'core' && to.first != 'core') {
    return 'core não pode depender de ${to.first}';
  }
  if (from.first != 'features') return _privateFile(to);
  if (to.first == 'app') return 'uma etapa não pode depender de app';
  if (to.first != 'features') return null;

  if (from[1] == to[1]) {
    if (from.length > 3 && from[2] == 'domain' && to[2] != 'domain') {
      return 'domain não pode depender de ${to[2]}';
    }
    if (from.length > 3 && from[2] == 'data' && to[2] == 'presentation') {
      return 'data não pode depender de presentation';
    }
    return null;
  }

  final (own, other) = (_stages.indexOf(from[1]), _stages.indexOf(to[1]));
  if (own < 0 || other < 0 || other > own) {
    return '${from[1]} não pode depender de ${to[1]}';
  }
  if (from.length > 3 &&
      from[2] != 'presentation' &&
      to.last != '${to[1]}_domain.dart') {
    return '${from[2]} só pode usar ${to[1]}_domain.dart';
  }
  return _privateFile(to);
}

/// De fora, uma etapa só é usada pelos arquivos da raiz dela.
String? _privateFile(List<String> to) => to.first == 'features' && to.length > 3
    ? 'use o arquivo público de ${to[1]}'
    : null;

void main() {
  test('as camadas e as etapas respeitam as dependências', () {
    const package = 'package:spriteflow/';
    final problems = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final file = entity.path.replaceAll(r'\', '/').substring('lib/'.length);
      for (final match in _import.allMatches(entity.readAsStringSync())) {
        final uri = match[1]!;
        final problem = uri.startsWith(package)
            ? problemOf(file, uri.substring(package.length))
            : file.contains('/domain/') &&
                  (uri.contains('riverpod') || uri.endsWith('/material.dart'))
            ? 'domain não pode usar $uri'
            : null;
        if (problem != null) problems.add('$file: $problem');
      }
    }
    expect(problems, isEmpty, reason: problems.join('\n'));
  });

  test('cada regra acusa quem a quebra', () {
    const grid = 'features/grid';
    for (final (file, imported) in [
      ('core/widgets/sf_app_bar.dart', 'app/app_router.dart'),
      ('core/widgets/sf_app_bar.dart', '$grid/grid.dart'),
      ('app/app_router.dart', '$grid/presentation/grid_page.dart'),
      ('$grid/presentation/grid_page.dart', 'app/app_router.dart'),
      ('$grid/presentation/grid_page.dart', 'features/editor/editor.dart'),
      ('$grid/domain/slice_spec.dart', '$grid/data/slicer.dart'),
      ('$grid/data/slicer.dart', '$grid/presentation/grid_page.dart'),
      ('features/editor/domain/editor_frame.dart', '$grid/grid.dart'),
      (
        'features/editor/presentation/editor_page.dart',
        '$grid/domain/sprite_frame.dart',
      ),
    ]) {
      expect(problemOf(file, imported), isNotNull, reason: '$file → $imported');
    }
  });
}
