part of '../usayd_illustration.dart';

/// Maps the light values baked into spot SVGs onto the active tokens
/// (canopy, book, accent-soft, raised, line-strong, ok, err, ai).
class _TokenColorMapper extends ColorMapper {
  const _TokenColorMapper(this.tokens);

  final UsaydColors tokens;

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) {
    final rgb = color.toARGB32() & 0x00FFFFFF;
    final mapped = switch (rgb) {
      0x8A5F12 => tokens.canopy,
      0x0F2529 => tokens.book,
      0xFBF0D9 || 0xFFE7AE => tokens.bgAccentSoft,
      0xFFFCF5 => tokens.bgRaised,
      0x8E8574 => tokens.lineStrong,
      0xA63A28 => tokens.err,
      0x2E6A4E => tokens.ok,
      0x2F5D62 => tokens.ai,
      0xE3EFE7 => tokens.okBg,
      _ => null,
    };
    return mapped?.withValues(alpha: color.a) ?? color;
  }
}
