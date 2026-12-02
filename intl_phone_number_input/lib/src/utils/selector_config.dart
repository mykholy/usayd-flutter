import 'package:intl_phone_number_input/src/models/country_model.dart';
import 'package:intl_phone_number_input/src/widgets/input_widget.dart';
import 'package:material_ui/material_ui.dart';

/// [CountryComparator] takes two countries: A and B.
///
/// Should return -1 if A precedes B, 0 if A is equal to B and 1 if B precedes A
typedef CountryComparator = int Function(Country, Country);

/// Opens a host-provided country picker; resolves to the picked country or
/// null when dismissed. [context] is the selector button's context.
typedef CountryPickerBuilder = Future<Country?> Function(
  BuildContext context,
  List<Country> countries,
  Country? selected,
);

/// Builds the selector button's content for the current [country].
typedef CountrySelectorBuilder = Widget Function(Country? country);

/// [SelectorConfig] contains selector button configurations
class SelectorConfig {
  /// [selectorType], for selector button type
  final PhoneInputSelectorType selectorType;

  /// [showFlags], displays flag along side countries info on selector button
  /// and list items within the selector
  final bool showFlags;

  /// [useEmoji], uses emoji flags instead of png assets
  final bool useEmoji;

  /// [countryComparator], sort the country list according to the comparator.
  ///
  /// Sorting is disabled by default
  final CountryComparator? countryComparator;

  /// [setSelectorButtonAsPrefixIcon], this sets/places the selector button inside the [TextField] as a prefixIcon.
  final bool setSelectorButtonAsPrefixIcon;

  /// Space before the flag icon
  final double? leadingPadding;

  /// Add white space for short dial code
  final bool trailingSpace;

  /// Use safe area for selectorType=BOTTOM_SHEET
  final bool useBottomSheetSafeArea;

  /// Usayd: replaces the built-in sheet/dialog (BOTTOM_SHEET / DIALOG types)
  /// so the host can render its own, correctly directed picker.
  final CountryPickerBuilder? pickerBuilder;

  /// Usayd: replaces the default flag + dial-code item on the button.
  final CountrySelectorBuilder? selectorBuilder;

  const SelectorConfig({
    this.selectorType = PhoneInputSelectorType.DROPDOWN,
    this.showFlags = true,
    this.useEmoji = false,
    this.countryComparator,
    this.setSelectorButtonAsPrefixIcon = false,
    this.leadingPadding,
    this.trailingSpace = true,
    this.useBottomSheetSafeArea = false,
    this.pickerBuilder,
    this.selectorBuilder,
  });
}
