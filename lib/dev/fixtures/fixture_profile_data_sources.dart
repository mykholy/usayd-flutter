import '../../core/contracts/api_contract.dart';
import '../../core/contracts/session_models.dart';
import '../../features/kids/data/datasources/kids_remote_data_source.dart';
import '../../features/kids/domain/entities/kids_entities.dart';
import '../../features/kids/domain/repositories/kids_repository.dart';
import '../../features/preferences/data/datasources/preferences_remote_data_source.dart';
import '../../features/preferences/domain/entities/preferences_entities.dart';
import 'fixture_home_catalog.dart';
import 'fixture_scenario.dart';
import 'fixture_time.dart';

/// SAMPLE preferences (Arabic · Saudi · Riyadh).
class FixturePreferencesDataSource implements PreferencesRemoteDataSource {
  FixturePreferencesDataSource(this.scenario);

  final FixtureScenario scenario;
  Preference _current = const Preference(
    locale: 'ar',
    countrySelected: 'SA',
    timezoneId: 'Asia/Riyadh',
    uiMode: 'professional',
  );

  @override
  Future<Preference> getPreferences() => scenario.run(() => _current);

  @override
  Future<Preference> patchPreferences(
    Preference preference, {
    required String idempotencyKey,
  }) async {
    _current = Preference(
      locale: preference.locale ?? _current.locale,
      countrySelected: preference.countrySelected ?? _current.countrySelected,
      timezoneId: preference.timezoneId ?? _current.timezoneId,
      uiMode: preference.uiMode ?? _current.uiMode,
    );
    return _current;
  }

  @override
  Future<AgeBand> getAgeBand() async => AgeBand.pro;

  @override
  Future<RegionOptions> getRegionOptions() => scenario.run(
    () => const RegionOptions(
      countries: [
        CountryOption(code: 'SA', currency: 'SAR'),
        CountryOption(code: 'EG', currency: 'EGP'),
      ],
      zoneIds: ['Asia/Riyadh', 'Africa/Cairo'],
    ),
  );
}

const _mulk = LocalizedText(ar: 'الملك', en: 'Al-Mulk');

/// SAMPLE kids data; the badge catalogue is owner content (D-36).
class FixtureKidsDataSource implements KidsRemoteDataSource {
  const FixtureKidsDataSource(this.scenario, this.time);

  final FixtureScenario scenario;
  final FixtureTime time;

  @override
  Future<KidsMissionView> getMission() => scenario.run(
    () => KidsMissionView(
      learnerName: sampleKidName,
      stars: 24,
      mission: const LocalizedText(
        ar: 'احفظ آيتين من سورة الملك',
        en: 'Memorize 2 ayat of Al-Mulk',
      ),
      week: const [true, true, true, true, false, false, false],
      lessonAt: time.todayUtc(14),
      zoneId: 'Asia/Riyadh',
      teacherNote: const LocalizedText(
        ar: 'أحسنت في المدود! استمر.',
        en: 'Great job on the madd! Keep going.',
      ),
    ),
  );

  @override
  Future<KidsPathView> getPath() => scenario.run(
    () => const KidsPathView(
      surah: _mulk,
      finishBadge: LocalizedText(ar: 'سورة كاملة', en: 'Whole surah'),
      stations: [
        KidsStationData(
          kind: KidsStationKind.ayat,
          status: KidsStationStatus.mastered,
          fromAyah: 1,
          toAyah: 2,
        ),
        KidsStationData(
          kind: KidsStationKind.ayat,
          status: KidsStationStatus.mastered,
          fromAyah: 3,
          toAyah: 4,
        ),
        KidsStationData(
          kind: KidsStationKind.ayat,
          status: KidsStationStatus.mastered,
          fromAyah: 5,
          toAyah: 6,
        ),
        KidsStationData(
          kind: KidsStationKind.ayat,
          status: KidsStationStatus.current,
          fromAyah: 7,
          toAyah: 8,
        ),
        KidsStationData(
          kind: KidsStationKind.ayat,
          status: KidsStationStatus.upcoming,
          fromAyah: 9,
          toAyah: 10,
        ),
        KidsStationData(
          kind: KidsStationKind.ayat,
          status: KidsStationStatus.upcoming,
          fromAyah: 11,
          toAyah: 12,
        ),
        KidsStationData(
          kind: KidsStationKind.surahReview,
          status: KidsStationStatus.upcoming,
        ),
      ],
    ),
  );

  @override
  Future<KidsStarsView> getAchievements() => scenario.run(
    () => const KidsStarsView(
      stars: 24,
      badges: [
        KidsBadge(
          artKey: 'sunrise',
          title: LocalizedText(ar: 'بداية مشرقة', en: 'Bright start'),
          caption: LocalizedText(ar: 'أول مهمة', en: 'First mission'),
          earned: true,
        ),
        KidsBadge(
          artKey: 'flame',
          title: LocalizedText(ar: '٧ قناديل', en: '7 lanterns'),
          caption: LocalizedText(ar: 'أسبوع كامل', en: 'Full week'),
          earned: true,
        ),
        KidsBadge(
          artKey: 'bookOpen',
          title: LocalizedText(ar: 'حافظ صغير', en: 'Young hafiz'),
          caption: LocalizedText(ar: 'أتقنت ١٠ آيات', en: 'Mastered 10 ayat'),
          earned: true,
        ),
        KidsBadge(
          artKey: 'mic',
          title: LocalizedText(ar: 'صوت جميل', en: 'Beautiful voice'),
          caption: LocalizedText(ar: 'لم تُفتح بعد', en: 'Not yet earned'),
          earned: false,
        ),
        KidsBadge(
          artKey: 'moonStar',
          title: LocalizedText(ar: 'ليلة الجمعة', en: 'Friday night'),
          caption: LocalizedText(ar: 'لم تُفتح بعد', en: 'Not yet earned'),
          earned: false,
        ),
        KidsBadge(
          artKey: 'crown',
          title: LocalizedText(ar: 'سورة كاملة', en: 'Whole surah'),
          caption: LocalizedText(ar: 'لم تُفتح بعد', en: 'Not yet earned'),
          earned: false,
        ),
      ],
    ),
    empty: () => const KidsStarsView(stars: 0),
  );
}

/// SAMPLE guardian PIN check (Q-PIN open): accepts `1234` only.
class FixtureGuardianPinVerifier implements GuardianPinVerifier {
  const FixtureGuardianPinVerifier();

  @override
  Future<bool> verify(String pin) async => pin == '1234';
}
