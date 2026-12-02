part of '../quran_reader_placeholder.dart';

/// One ayah slot. The ﴿n﴾ marker uses Arabic-Indic digits as in the design;
/// it is a reference marker, not Quran text.
class _AyahSlot extends StatelessWidget {
  const _AyahSlot({required this.number, required this.highlighted});

  final int number;
  final bool highlighted;

  static const _digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

  String get _marker =>
      '﴿${number.toString().split('').map((d) => _digits[int.parse(d)]).join()}﴾';

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: UsaydSpace.s10,
        vertical: UsaydSpace.s6,
      ),
      decoration: BoxDecoration(
        color: highlighted ? c.bgAccentSoft : null,
        borderRadius: BorderRadius.circular(UsaydSpace.s10),
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: context.l10n.quranAyahPlaceholder,
                style: t.body.copyWith(
                  color: c.tx2,
                  decoration: TextDecoration.underline,
                  decorationStyle: TextDecorationStyle.dotted,
                  decorationColor: c.lineStrong,
                ),
              ),
              TextSpan(
                text: ' $_marker',
                style: t.body.copyWith(color: c.txAccent),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
