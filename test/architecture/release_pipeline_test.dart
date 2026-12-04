import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

/// USYD-83: guards for release signing and the store pipeline. They read the
/// workflows, the Gradle signing setup and the ignore rules, so that a later
/// change cannot quietly expose a secret, publish a signed build or skip the
/// release approval. See docs/RELEASE_CHECKLIST.md.
void main() {
  final workflows = <String, Map<Object?, Object?>>{
    for (final file
        in Directory('.github/workflows').listSync().whereType<File>().where(
          (f) => f.path.endsWith('.yml') || f.path.endsWith('.yaml'),
        ))
      file.uri.pathSegments.last:
          loadYaml(file.readAsStringSync()) as Map<Object?, Object?>,
  };

  Map<Object?, Object?> jobsOf(String workflow) =>
      workflows[workflow]!['jobs']! as Map<Object?, Object?>;

  test('the workflows are found', () {
    expect(workflows.keys, containsAll(['release.yml', 'flavor-builds.yml']));
  });

  group('store release (release.yml)', () {
    final release = workflows['release.yml']!;
    final jobs = jobsOf('release.yml');

    test('is started by hand only, never by a pull request or push', () {
      expect(_triggers(release), {'workflow_dispatch'});
    });

    test('has read-only repository permissions', () {
      expect(release['permissions'], {'contents': 'read'});
    });

    test('reads secrets only in jobs behind the release environment', () {
      expect(
        _secrets({...release}..remove('jobs')),
        isEmpty,
        reason: 'workflow-level env must not hold secrets',
      );
      for (final MapEntry(key: name, value: job as Map) in jobs.entries) {
        if (_secrets(job).isEmpty) continue;
        expect(_environment(job), 'release', reason: '$name reads secrets');
        expect(
          _needs(job),
          contains('preflight'),
          reason: '$name must wait for the preflight checks',
        );
      }
    });

    test('checks the branch, the draft rule and the reviewer first', () {
      final preflight = jobs['preflight']! as Map;
      expect(_environment(preflight), isNull);
      expect(_secrets(preflight), isEmpty);
      final scripts = _runScripts(preflight).join('\n');
      expect(scripts, contains('refs/heads/main'));
      expect(scripts, contains('production'));
      expect(scripts, contains('required_reviewers'));
    });

    test('checks the upload signature before uploading to Play', () {
      final steps = _steps(jobs['android']! as Map);
      final verify = steps.indexWhere(
        (s) => '${s['run']}'.contains(
          'verify_release_signing.sh "\$AAB" --expect-sha256',
        ),
      );
      final upload = steps.indexWhere(
        (s) => '${s['uses']}'.startsWith('r0adkll/upload-google-play@'),
      );
      expect(verify, isNonNegative);
      expect(upload, greaterThan(verify));
    });

    test('uploads nothing as a workflow artifact', () {
      for (final job in jobs.values) {
        for (final step in _steps(job! as Map)) {
          expect(
            '${step['uses']}',
            isNot(startsWith('actions/upload-artifact')),
          );
        }
      }
    });

    test('pins every action to a commit', () {
      final pinned = RegExp(r'^[\w.-]+/[\w./-]+@[0-9a-f]{40}$');
      for (final job in jobs.values) {
        for (final step in _steps(job! as Map)) {
          final uses = step['uses'];
          if (uses != null) expect(uses, matches(pinned));
        }
      }
    });
  });

  group('every other workflow', () {
    // The AI review reads its key only for branches of this repository.
    const allowedSecrets = {
      'ai-review.yml': {'GEMINI_API_KEY'},
    };

    test('reads no secrets except the allowed ones', () {
      for (final MapEntry(key: file, value: workflow) in workflows.entries) {
        if (file == 'release.yml') continue;
        expect(
          _secrets(workflow),
          everyElement(isIn(allowedSecrets[file] ?? const <String>{})),
          reason: file,
        );
      }
    });

    test('pull_request_target workflows never check out code', () {
      for (final MapEntry(key: file, value: workflow) in workflows.entries) {
        if (!_triggers(workflow).contains('pull_request_target')) continue;
        for (final job in (workflow['jobs']! as Map).values) {
          for (final step in _steps(job! as Map)) {
            expect(
              '${step['uses']}',
              isNot(startsWith('actions/checkout')),
              reason: '$file runs with this repository token for fork PRs',
            );
          }
        }
      }
    });
  });

  test('pull requests check release signing with a throwaway key only', () {
    final job = jobsOf('flavor-builds.yml')['android-release-signing']! as Map;
    expect(_environment(job), isNull);
    expect(_secrets(job), isEmpty);
    for (final step in _steps(job)) {
      expect('${step['uses']}', isNot(startsWith('actions/upload-artifact')));
    }
    final scripts = _runScripts(job).join('\n');
    expect(scripts, contains('keytool -genkeypair'));
    expect(scripts, contains('--expect-unsigned'));
    expect(scripts, contains(r'--expect-sha256 "$THROWAWAY_SHA256"'));
  });

  test('release builds use JDK 21 (Android lint needs it with AGP 9)', () {
    for (final job in [
      jobsOf('release.yml')['android']! as Map,
      jobsOf('flavor-builds.yml')['android-release-signing']! as Map,
    ]) {
      final java = _steps(
        job,
      ).where((s) => '${s['uses']}'.startsWith('actions/setup-java@')).single;
      expect((java['with']! as Map)['java-version'], '21');
    }
  });

  group('Android release signing', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();

    test('release builds use the release key or stay unsigned', () {
      expect(
        gradle,
        contains('signingConfig = signingConfigs.findByName("release")'),
      );
      expect(
        gradle,
        isNot(
          matches(
            RegExp(
              r'signingConfigs\s*\.\s*(getByName|findByName)\s*\(\s*"debug"'
              r'|signingConfigs\s*\.\s*debug\b',
            ),
          ),
        ),
        reason: 'debug keys are never used for release',
      );
    });

    test(
      'keys, certificates, signing values and Firebase config are ignored',
      () {
        bool ignored(String path) =>
            Process.runSync('git', [
              'check-ignore',
              '--no-index',
              '-q',
              path,
            ]).exitCode ==
            0;
        for (final path in [
          'config/signing/key.properties',
          'config/signing/upload-keystore.jks',
          'config/prod/google-services.json',
          'config/prod/GoogleService-Info.plist',
          'android/key.properties',
          'android/app/upload-keystore.jks',
          'upload.keystore',
          'release.jks',
          'ios/dist.p12',
          'AuthKey_ABC123.p8',
          'ios/Usayd_AppStore.mobileprovision',
        ]) {
          expect(ignored(path), isTrue, reason: path);
        }
        expect(ignored('config/README.md'), isFalse);
      },
    );
  });
}

Set<String> _triggers(Map<Object?, Object?> workflow) =>
    switch (workflow['on']) {
      final String on => {on},
      final List<Object?> on => {...on.cast<String>()},
      final Map<Object?, Object?> on => {...on.keys.cast<String>()},
      _ => const {},
    };

Object? _environment(Map<Object?, Object?> job) => switch (job['environment']) {
  final Map<Object?, Object?> env => env['name'],
  final env => env,
};

List<Object?> _needs(Map<Object?, Object?> job) => switch (job['needs']) {
  final String needs => [needs],
  final List<Object?> needs => needs,
  _ => const [],
};

List<Map<Object?, Object?>> _steps(Map<Object?, Object?> job) =>
    (job['steps'] as List<Object?>? ?? const []).cast();

Iterable<String> _runScripts(Map<Object?, Object?> job) =>
    _steps(job).map((s) => s['run']).whereType<String>();

/// Every string in [node]: keys, values and list items.
Iterable<String> _strings(Object? node) sync* {
  switch (node) {
    case final String s:
      yield s;
    case final Map<Object?, Object?> m:
      for (final MapEntry(:key, :value) in m.entries) {
        yield* _strings(key);
        yield* _strings(value);
      }
    case final List<Object?> l:
      for (final v in l) {
        yield* _strings(v);
      }
  }
}

/// Names of the secrets that [node] reads (`secrets.NAME`), plus `[dynamic]`
/// for `secrets[…]` and `inherit` for `secrets: inherit`.
Set<String> _secrets(Object? node) {
  final reference = RegExp(r'secrets\s*(?:\.\s*(\w+)|(\[))');
  return {
    for (final s in _strings(node))
      for (final m in reference.allMatches(s)) m.group(1) ?? '[dynamic]',
    if (node is Map && node['secrets'] == 'inherit') 'inherit',
  };
}
