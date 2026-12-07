import 'package:material_ui/material_ui.dart';

import '../../config/interface_mode.dart';

part 'items/type_families.dart';
part 'items/type_scale_ar.dart';
part 'items/type_scale_en.dart';

/// Locale-specific type scale (§5.2 of the UI build prompt, `tokens.json`).
///
/// Headings use Alexandria, body copy IBM Plex Sans Arabic and the [hand]
/// kicker Aref Ruqaa. Arabic body line-height never drops below 1.6. Kids mode raises body to
/// 16 px (`AGE_ADAPTIVE_UI.md`).
@immutable
class UsaydTypography extends ThemeExtension<UsaydTypography> {
  const UsaydTypography({
    required this.displayXL,
    required this.displayL,
    required this.h1,
    required this.h2,
    required this.h3,
    required this.title,
    required this.bodyL,
    required this.body,
    required this.bodyS,
    required this.caption,
    required this.label,
    required this.labelS,
    required this.numeric,
    required this.hand,
    required this.quranReaderL,
    required this.quranReaderM,
    required this.quranInline,
  });

  /// Builds the scale for a language, colour and interface mode.
  factory UsaydTypography.build({
    required bool arabic,
    required Color color,
    required InterfaceMode mode,
  }) {
    final base = arabic ? _arabicScale : _englishScale;
    final scaled = switch (mode) {
      InterfaceMode.kids => base._kids(),
      InterfaceMode.pro => base,
    };
    return scaled._tinted(color);
  }

  final TextStyle displayXL, displayL, h1, h2, h3, title;
  final TextStyle bodyL, body, bodyS, caption, label, labelS, numeric;

  /// Handwritten kicker (Aref Ruqaa) above a heading: one short line only.
  final TextStyle hand;

  /// Reserved for licensed Quran text only (O-06). Never used for UI copy.
  final TextStyle quranReaderL, quranReaderM, quranInline;

  UsaydTypography _map(TextStyle Function(TextStyle s) f) => UsaydTypography(
    displayXL: f(displayXL),
    displayL: f(displayL),
    h1: f(h1),
    h2: f(h2),
    h3: f(h3),
    title: f(title),
    bodyL: f(bodyL),
    body: f(body),
    bodyS: f(bodyS),
    caption: f(caption),
    label: f(label),
    labelS: f(labelS),
    numeric: f(numeric),
    hand: f(hand),
    quranReaderL: f(quranReaderL),
    quranReaderM: f(quranReaderM),
    quranInline: f(quranInline),
  );

  UsaydTypography _tinted(Color color) => _map((s) => s.copyWith(color: color));

  UsaydTypography _kids() => copyWithSizes(body: _resize(body, 16, 28));

  static TextStyle _resize(TextStyle s, double size, double line) =>
      s.copyWith(fontSize: size, height: line / size);

  /// Returns a copy with selected styles replaced.
  UsaydTypography copyWithSizes({
    TextStyle? body,
    TextStyle? bodyS,
    TextStyle? title,
    TextStyle? label,
    TextStyle? labelS,
    TextStyle? caption,
  }) => UsaydTypography(
    displayXL: displayXL,
    displayL: displayL,
    h1: h1,
    h2: h2,
    h3: h3,
    title: title ?? this.title,
    bodyL: bodyL,
    body: body ?? this.body,
    bodyS: bodyS ?? this.bodyS,
    caption: caption ?? this.caption,
    label: label ?? this.label,
    labelS: labelS ?? this.labelS,
    numeric: numeric,
    hand: hand,
    quranReaderL: quranReaderL,
    quranReaderM: quranReaderM,
    quranInline: quranInline,
  );

  @override
  UsaydTypography copyWith() => this;

  @override
  UsaydTypography lerp(ThemeExtension<UsaydTypography>? other, double t) {
    if (other is! UsaydTypography) return this;
    return t < 0.5 ? this : other;
  }
}
