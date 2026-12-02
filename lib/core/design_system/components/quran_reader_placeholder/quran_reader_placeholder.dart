import 'package:material_ui/material_ui.dart';
import '../../foundation/usayd_icons.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';
import '../status_chip/status_chip.dart';

part 'items/ayah_slot.dart';

/// Quran area placeholder (non-negotiable §2.2, decision O-06).
///
/// Never renders Quran text: each ayah is a slot reading “Ayah text from the
/// licensed Quran source” with its number marker, plus the surah reference
/// and the licensing note. No illustration is ever placed here.
class QuranReaderPlaceholder extends StatelessWidget {
  const QuranReaderPlaceholder({
    super.key,
    required this.surahName,
    required this.ayahNumbers,
    this.highlighted,
  });

  /// Reference label from the content service (e.g. “Surah Al-Baqarah”).
  final String surahName;
  final List<int> ayahNumbers;
  final int? highlighted;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: UsaydSpace.s20,
        vertical: UsaydSpace.s20,
      ),
      decoration: BoxDecoration(
        color: c.bgRaised,
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(UsaydRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s6,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: UsaydSpace.s8,
            runSpacing: UsaydSpace.s4,
            children: [
              Text(surahName, style: t.title),
              StatusChip(
                label: l10n.quranLicensedPending,
                tone: ChipTone.lock,
                icon: UsaydIcons.lock,
              ),
            ],
          ),
          for (final n in ayahNumbers)
            _AyahSlot(number: n, highlighted: n == highlighted),
          Text(l10n.quranSourceNote, style: t.caption.copyWith(color: c.tx3)),
        ],
      ),
    );
  }
}
