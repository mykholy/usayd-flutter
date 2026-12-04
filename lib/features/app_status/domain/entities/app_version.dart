/// A semantic app version, `major.minor.patch` (USYD-755).
///
/// Parsing is lenient so the app never fails on the server's or the
/// platform's spelling: `1.4` is `1.4.0`, a leading `v` is ignored, and a
/// build (`+42`) or pre-release (`-beta`) suffix is dropped. The store
/// compares builds; the gate compares releases.
class AppVersion implements Comparable<AppVersion> {
  const AppVersion(this.major, [this.minor = 0, this.patch = 0]);

  final int major;
  final int minor;
  final int patch;

  /// Null when [text] has no number to read.
  static AppVersion? tryParse(String? text) {
    final core = text
        ?.trim()
        .replaceFirst(RegExp('^[vV]'), '')
        .split(RegExp('[+-]'))[0];
    if (core == null || core.isEmpty) return null;
    final parts = core.split('.');
    if (parts.length > 3) return null;
    final numbers = <int>[];
    for (final p in parts) {
      final n = int.tryParse(p);
      if (n == null || n < 0) return null;
      numbers.add(n);
    }
    while (numbers.length < 3) {
      numbers.add(0);
    }
    return AppVersion(numbers[0], numbers[1], numbers[2]);
  }

  @override
  int compareTo(AppVersion other) {
    if (major != other.major) return major.compareTo(other.major);
    if (minor != other.minor) return minor.compareTo(other.minor);
    return patch.compareTo(other.patch);
  }

  bool operator <(AppVersion other) => compareTo(other) < 0;

  bool operator >=(AppVersion other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) =>
      other is AppVersion && compareTo(other) == 0;

  @override
  int get hashCode => Object.hash(major, minor, patch);

  @override
  String toString() => '$major.$minor.$patch';
}
