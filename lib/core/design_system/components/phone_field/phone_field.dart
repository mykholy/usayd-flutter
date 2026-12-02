import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:material_ui/material_ui.dart';

import '../../foundation/usayd_icons.dart';
import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';
import '../field_label/field_label.dart';
import '../field_message/field_message.dart';
import '../field_shell/field_shell.dart';

part 'items/country_picker_sheet.dart';
part 'items/country_row.dart';
part 'items/country_search_box.dart';
part 'items/dial_code_chip.dart';

/// What [PhoneField] reports on every edit. [e164] is ready for the API
/// (`+966501234567`); [valid] comes from libphonenumber for [iso].
class PhoneEntry {
  const PhoneEntry({
    required this.e164,
    required this.iso,
    required this.dialCode,
    required this.valid,
  });

  static const empty = PhoneEntry(
    e164: '',
    iso: '',
    dialCode: '',
    valid: false,
  );

  final String e164;
  final String iso;
  final String dialCode;
  final bool valid;

  bool get isEmpty => e164.isEmpty || e164 == dialCode;
}

/// Phone number with a country / calling-code picker inside the Usayd
/// [FieldShell] (vendored intl_phone_number_input).
///
/// Direction: the code + number row is always LTR (a number reads
/// “+966 5…” in every language, as in UX-MOBILE-001), while the label,
/// helper and the country picker sheet follow the app direction. Arabic-
/// Indic digits typed on an Arabic keyboard are accepted. The hint is the
/// selected country's example mobile number.
class PhoneField extends StatefulWidget {
  const PhoneField({
    super.key,
    required this.label,
    required this.onChanged,
    required this.searchHint,
    this.initialIso = 'SA',
    this.countries,
    this.controller,
    this.required = false,
    this.errorText,
    this.helperText,
    this.textInputAction,
    this.onSubmitted,
  });

  final String label;
  final ValueChanged<PhoneEntry> onChanged;

  /// Hint of the search box in the country sheet.
  final String searchHint;

  /// ISO 3166-1 alpha-2 selected on first build.
  final String initialIso;

  /// Optional ISO allow-list; all countries when null.
  final List<String>? countries;
  final TextEditingController? controller;
  final bool required;
  final String? errorText;
  final String? helperText;
  final TextInputAction? textInputAction;
  final VoidCallback? onSubmitted;

  @override
  State<PhoneField> createState() => _PhoneFieldState();
}

class _PhoneFieldState extends State<PhoneField> {
  final _focus = FocusNode();
  PhoneNumber? _number;
  bool _valid = false;

  /// Created once: the package compares `initialValue` by a random
  /// per-instance hash, so a fresh `PhoneNumber` on every build makes it
  /// reload and reset the picked country to [PhoneField.initialIso].
  late PhoneNumber _initial = PhoneNumber(isoCode: widget.initialIso);

  /// Selected country (drives the example hint).
  late String _iso = widget.initialIso;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(PhoneField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialIso != widget.initialIso) {
      _initial = PhoneNumber(isoCode: widget.initialIso);
      _iso = widget.initialIso;
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _emit() {
    final n = _number;
    if (n == null) return;
    widget.onChanged(
      PhoneEntry(
        e164: n.phoneNumber ?? '',
        iso: n.isoCode ?? '',
        dialCode: n.dialCode ?? '',
        valid: _valid,
      ),
    );
  }

  /// Opens the picker in the app's direction. `this.context` sits above
  /// the LTR wrapper below, so Arabic gets a right-to-left sheet.
  Future<Country?> _pick(List<Country> countries, Country? selected) =>
      CountryPickerSheet.show(
        context,
        countries: countries,
        selected: selected,
        searchHint: widget.searchHint,
      );

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    final error = widget.errorText;
    final text = t.body.copyWith(color: c.tx, letterSpacing: 0.5);
    final locale = Localizations.localeOf(context).languageCode;
    final example = PhoneNumberUtil.exampleMobile(_iso);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s6,
      children: [
        FieldLabel(text: widget.label, required: widget.required),
        Directionality(
          textDirection: TextDirection.ltr,
          child: FieldShell(
            focused: _focus.hasFocus,
            hasError: error != null,
            child: Semantics(
              label: widget.label,
              hint: error ?? widget.helperText,
              container: true,
              child: Material(
                type: MaterialType.transparency,
                child: InternationalPhoneNumberInput(
                  initialValue: _initial,
                  countries: widget.countries,
                  locale: locale,
                  textFieldController: widget.controller,
                  focusNode: _focus,
                  keyboardAction: widget.textInputAction,
                  onFieldSubmitted: (_) => widget.onSubmitted?.call(),
                  autofillHints: const [AutofillHints.telephoneNumberNational],
                  selectorConfig: SelectorConfig(
                    selectorType: PhoneInputSelectorType.BOTTOM_SHEET,
                    useBottomSheetSafeArea: true,
                    leadingPadding: UsaydSpace.s12,
                    trailingSpace: false,
                    pickerBuilder: (_, countries, selected) =>
                        _pick(countries, selected),
                    selectorBuilder: (country) => _DialCodeChip(
                      country: country,
                      locale: locale,
                      focused: _focus.hasFocus,
                    ),
                  ),
                  spaceBetweenSelectorAndTextField: 0,
                  selectorTextStyle: text.copyWith(fontWeight: FontWeight.w600),
                  textStyle: text,
                  cursorColor: c.focus,
                  // The package draws its own grey pill + outline around the
                  // number; clear both so the [FieldShell] fill is the only
                  // surface (matching the text and password fields).
                  fillColor: Colors.transparent,
                  borderColor: Colors.transparent,
                  errorBorderColor: Colors.transparent,
                  flagBackgroundColor: _focus.hasFocus
                      ? c.bgSubtle
                      : c.bgRaised,
                  errorMessage: null,
                  inputDecoration: InputDecoration(
                    border: InputBorder.none,
                    filled: false,
                    fillColor: Colors.transparent,
                    isDense: true,
                    hintText: example,
                    hintStyle: text.copyWith(color: c.tx3),
                    contentPadding: const EdgeInsets.fromLTRB(
                      UsaydSpace.s8,
                      UsaydSpace.s12,
                      UsaydSpace.s12,
                      UsaydSpace.s12,
                    ),
                  ),
                  searchBoxDecoration: InputDecoration(
                    hintText: widget.searchHint,
                  ),
                  onInputChanged: (n) {
                    _number = n;
                    final iso = n.isoCode;
                    if (iso != null && iso.isNotEmpty && iso != _iso) {
                      setState(() => _iso = iso);
                    }
                    _emit();
                  },
                  onInputValidated: (v) {
                    _valid = v;
                    _emit();
                  },
                ),
              ),
            ),
          ),
        ),
        if (error != null || widget.helperText != null)
          FieldMessage(error: error, helper: widget.helperText),
      ],
    );
  }
}
