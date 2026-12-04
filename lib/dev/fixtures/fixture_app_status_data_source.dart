import '../../core/app_info/app_build_info.dart';
import '../../core/common/clock.dart';
import '../../core/contracts/api_contract.dart';
import '../../features/app_status/data/datasources/app_status_remote_data_source.dart';
import '../../features/app_status/domain/entities/app_status.dart';
import '../../features/app_status/domain/entities/app_version.dart';
import 'fixture_scenario.dart';

/// SAMPLE app status for the dev menu (USYD-755): no request is sent. The
/// versions are relative to this build, so the screens show real numbers.
class FixtureAppStatusDataSource implements AppStatusRemoteDataSource {
  const FixtureAppStatusDataSource(this._scenario, this._build, this._clock);

  final FixtureScenario _scenario;
  final AppBuildInfo _build;
  final Clock _clock;

  static const _notes = LocalizedText(
    ar: 'دخول أسرع إلى الحصة، وملاحظات تلاوة أوضح، وإصلاحات صغيرة.',
    en: 'Faster lesson start, clearer recitation feedback, and small fixes.',
  );

  @override
  Future<AppStatus?> getStatus() async {
    final current = AppVersion.tryParse(_build.version) ?? const AppVersion(0);
    final next = AppVersion(current.major, current.minor + 1);
    const store =
        'https://play.google.com/store/apps/details?id=academy.usayd.learner';
    return switch (_scenario.appStatus) {
      AppStatusScenario.normal => AppStatus.open,
      AppStatusScenario.optionalUpdate => AppStatus(
        latestVersion: next,
        storeUrl: store,
        releaseNotes: _notes,
      ),
      AppStatusScenario.forceUpdate => AppStatus(
        minimumVersion: next,
        latestVersion: next,
        storeUrl: store,
        releaseNotes: _notes,
      ),
      AppStatusScenario.maintenance => AppStatus(
        maintenance: true,
        maintenanceEndsAt: _clock.nowUtc().add(const Duration(minutes: 45)),
      ),
    };
  }
}
