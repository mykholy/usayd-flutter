import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Project UI conventions (UI build prompt §4.1 and §15) enforced in CI.
void main() {
  final files = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .map(
        (f) => (path: f.path.replaceAll('\\', '/'), text: f.readAsStringSync()),
      )
      .where((f) => !f.path.startsWith('lib/core/l10n/gen/'))
      .toList();

  List<String> offenders(bool Function(({String path, String text}) f) bad) => [
    for (final f in files)
      if (bad(f)) f.path,
  ];

  test('no hex colours in features (use tokens)', () {
    expect(
      offenders(
        (f) =>
            f.path.startsWith('lib/features/') &&
            RegExp(r'Color\(0x').hasMatch(f.text),
      ),
      isEmpty,
    );
  });

  test('no raw TextStyle(fontSize:) outside the type tokens', () {
    expect(
      offenders(
        (f) =>
            !f.path.startsWith('lib/core/design_system/tokens/') &&
            RegExp(r'TextStyle\(\s*fontSize').hasMatch(f.text),
      ),
      isEmpty,
    );
  });

  test('no `Widget _build…` helper methods (use private widgets in parts)', () {
    expect(
      offenders((f) => RegExp(r'Widget\s+_build\w*\(').hasMatch(f.text)),
      isEmpty,
    );
  });

  test('part files use the URI form and contain no imports', () {
    final parts = files.where((f) => f.text.trimLeft().startsWith('part of'));
    expect(parts, isNotEmpty);
    for (final p in parts) {
      expect(
        RegExp(r"^part of '[^']+\.dart';", multiLine: true).hasMatch(p.text),
        isTrue,
        reason: p.path,
      );
      expect(
        RegExp(r'^import ', multiLine: true).hasMatch(p.text),
        isFalse,
        reason: p.path,
      );
    }
  });

  test('files stay under the 250-line hard cap', () {
    // Pre-existing transport/offline files (tested, out of this UI scope);
    // split in their own ticket. No new exemptions.
    const legacy = {
      'lib/core/network/api_client.dart',
      'lib/core/offline/sync_engine.dart',
    };
    expect(
      offenders(
        (f) => !legacy.contains(f.path) && '\n'.allMatches(f.text).length > 250,
      ),
      isEmpty,
    );
  });

  test('production code never imports lib/dev (fixtures stay dev-only)', () {
    expect(
      offenders(
        (f) =>
            !f.path.startsWith('lib/dev/') &&
            f.path != 'lib/main_dev.dart' &&
            RegExp(
              r'''import\s+['"](package:usayd_flutter/dev/|(\.\./)+dev/|dev/)''',
            ).hasMatch(f.text),
      ),
      isEmpty,
    );
  });

  test('screens do not wrap themselves in BlocProvider (pass bloc:)', () {
    expect(
      offenders(
        (f) =>
            f.path.contains('/presentation/') &&
            f.text.contains('BlocProvider('),
      ),
      isEmpty,
    );
  });
}
