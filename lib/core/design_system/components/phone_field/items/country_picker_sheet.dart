part of '../phone_field.dart';

/// Usayd country-code picker (replaces the package sheet).
///
/// Follows the app direction (RTL in Arabic), shows the academy's main
/// markets first, then every country A–Z by its localized name. Search
/// matches Arabic names (hamza/ta-marbuta/alef-maqsura insensitive), English
/// names, ISO codes and dial codes — with or without “+”, in Arabic-Indic or
/// Latin digits.
abstract final class CountryPickerSheet {
  /// Presentation shortlist (Saudi Arabia, Egypt, Gulf, Jordan).
  static const suggested = ['SA', 'EG', 'AE', 'KW', 'QA', 'BH', 'OM', 'JO'];

  static Future<Country?> show(
    BuildContext context, {
    required List<Country> countries,
    required Country? selected,
    required String searchHint,
  }) {
    final direction = Directionality.of(context);
    return showModalBottomSheet<Country>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Directionality(
        textDirection: direction,
        child: _CountryPickerBody(
          countries: countries,
          selected: selected,
          searchHint: searchHint,
        ),
      ),
    );
  }

  /// Folds Arabic letter variants and case for search and sorting.
  static String fold(String value) => toLatinDigits(value)
      .toLowerCase()
      .replaceAll(RegExp('[أإآٱ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .replaceAll(RegExp('[ً-ْـ]'), '')
      .trim();

  static bool matches(Country c, String query, String locale) {
    final q = fold(query);
    if (q.isEmpty) return true;
    final digits = q.startsWith('+') ? q.substring(1) : q;
    final numeric = RegExp(r'^\d+$').hasMatch(digits);
    return fold(Utils.getCountryName(c, locale) ?? '').contains(q) ||
        fold(c.name ?? '').contains(q) ||
        (c.alpha2Code ?? '').toLowerCase() == q ||
        (numeric && (c.dialCode ?? '').replaceAll('+', '').startsWith(digits));
  }
}

class _CountryPickerBody extends StatefulWidget {
  const _CountryPickerBody({
    required this.countries,
    required this.selected,
    required this.searchHint,
  });

  final List<Country> countries;
  final Country? selected;
  final String searchHint;

  @override
  State<_CountryPickerBody> createState() => _CountryPickerBodyState();
}

class _CountryPickerBodyState extends State<_CountryPickerBody> {
  final _search = TextEditingController();
  final _focus = FocusNode();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    _focus.dispose();
    super.dispose();
  }

  List<Country> _sorted(String locale) {
    String key(Country c) =>
        CountryPickerSheet.fold(Utils.getCountryName(c, locale) ?? '');
    return [...widget.countries]..sort((a, b) => key(a).compareTo(key(b)));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final all = _sorted(locale);
    final selectedIso = widget.selected?.alpha2Code;
    final searching = _query.trim().isNotEmpty;
    final results = searching
        ? all
              .where((x) => CountryPickerSheet.matches(x, _query, locale))
              .toList()
        : all;
    final byIso = {for (final x in widget.countries) x.alpha2Code: x};
    final suggested = [
      for (final iso in CountryPickerSheet.suggested) ?byIso[iso],
    ];

    Widget row(Country x, {bool shortlist = false}) => _CountryRow(
      key: Key(
        shortlist
            ? 'intl_country_${x.alpha2Code}_suggested'
            : 'intl_country_${x.alpha2Code}_key',
      ),
      country: x,
      locale: locale,
      selected: x.alpha2Code == selectedIso,
    );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.88,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, controller) => Material(
          color: c.bgRaised,
          clipBehavior: Clip.antiAlias,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(UsaydRadius.xl),
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: UsaydSpace.s10),
              Container(
                width: UsaydSize.grabHandleWidth,
                height: UsaydSize.grabHandleHeight,
                decoration: BoxDecoration(
                  color: c.lineStrong,
                  borderRadius: BorderRadius.circular(UsaydRadius.full),
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  UsaydSpace.gutter,
                  UsaydSpace.s8,
                  UsaydSpace.s4,
                  UsaydSpace.s4,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          l10n.phonePickerTitle,
                          style: context.type.h3,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.commonClose,
                      icon: Icon(UsaydIcons.x, color: c.tx2),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  UsaydSpace.gutter,
                  UsaydSpace.s4,
                  UsaydSpace.gutter,
                  UsaydSpace.s8,
                ),
                child: _SearchBox(
                  controller: _search,
                  focusNode: _focus,
                  hint: widget.searchHint,
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              Expanded(
                child: CustomScrollView(
                  controller: controller,
                  slivers: [
                    if (!searching && suggested.isNotEmpty) ...[
                      SliverToBoxAdapter(
                        child: _SectionHeader(l10n.phoneSuggested),
                      ),
                      SliverList.list(
                        children: [
                          for (final x in suggested) row(x, shortlist: true),
                        ],
                      ),
                      SliverToBoxAdapter(
                        child: _SectionHeader(l10n.phoneAllCountries),
                      ),
                    ],
                    if (results.isEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(UsaydSpace.s32),
                          child: Text(
                            l10n.phoneNoMatch,
                            textAlign: TextAlign.center,
                            style: context.type.body.copyWith(color: c.tx2),
                          ),
                        ),
                      )
                    else
                      SliverList.builder(
                        itemCount: results.length,
                        itemBuilder: (_, i) => row(results[i]),
                      ),
                    const SliverToBoxAdapter(
                      child: SizedBox(height: UsaydSpace.s24),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
