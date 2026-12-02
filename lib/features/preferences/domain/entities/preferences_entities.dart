import '../../../../core/contracts/api_contract.dart';

/// Age band entered at sign-up (the only source of the default style).
enum AgeBand { kids, pro, simple, unknown }

/// A selectable country (market) option.
class CountryOption {
  const CountryOption({required this.code, required this.currency});

  /// ISO 3166-1 alpha-2.
  final String code;

  /// ISO 4217.
  final String currency;
}

/// Options for UX-GLOB-017.
class RegionOptions {
  const RegionOptions({required this.countries, required this.zoneIds});

  @ApiGap('Supported markets list (O-01) has no approved read operation.')
  final List<CountryOption> countries;
  final List<String> zoneIds;
}
