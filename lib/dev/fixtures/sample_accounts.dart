import '../../core/base/dependency_injection.dart';
import '../../core/blocs/app_preferences_cubit/app_preferences_cubit.dart';
import '../../core/config/interface_mode.dart';
import '../../features/subscription/data/datasources/activation_remote_data_source.dart';
import '../../features/subscription/data/datasources/billing_remote_data_source.dart';
import '../../features/subscription/data/datasources/renewal_remote_data_source.dart';
import '../../features/subscription/data/datasources/subscription_remote_data_source.dart';
import '../../features/subscription/domain/entities/activation_entities.dart';
import '../../features/subscription/domain/entities/billing_entities.dart';
import '../../features/subscription/presentation/view_models/plan_sheet_view_model.dart';
import 'fixture_activation_data_source.dart';
import 'fixture_billing_data_source.dart';
import 'fixture_renewal_data_source.dart';
import 'fixture_scenario.dart';
import 'fixture_subscription_data_source.dart';

/// The learners of the subscription journey on sample data (USYD-784). Each
/// one sets the sample subscription; lessons on Today and Schedule are the
/// same sample lessons for all of them.
enum SampleAccount {
  newLearner,
  active,
  pastDue,
  expired,

  /// Has no plan of their own; one child subscribes, one never did.
  guardianTwoChildren,
  kidsChild,
}

/// Switches the sample server to [account]: the subscription, renewal,
/// activation and the choices made so far. It does not undo what was done on
/// the sample server (refund requests, cancelled lessons, consent changes);
/// restart the app for that.
void useSampleAccount(SampleAccount account) {
  sl<FixtureScenario>().value = FixtureState.data;
  (sl<BillingRemoteDataSource>() as FixtureBillingDataSource)
    ..status = switch (account) {
      SampleAccount.newLearner ||
      SampleAccount.guardianTwoChildren => BillingStatus.none,
      SampleAccount.active || SampleAccount.kidsChild => BillingStatus.active,
      SampleAccount.pastDue => BillingStatus.pastDue,
      SampleAccount.expired => BillingStatus.expired,
    }
    ..childStatus = BillingStatus.active
    ..canResubscribe = true;
  final sales =
      sl<SubscriptionRemoteDataSource>() as FixtureSubscriptionDataSource;
  sales
    ..takenStarts.clear()
    ..nextQuoteChanges = false
    ..hasPlan = switch (account) {
      SampleAccount.active ||
      SampleAccount.pastDue ||
      SampleAccount.kidsChild => true,
      SampleAccount.newLearner ||
      SampleAccount.expired ||
      SampleAccount.guardianTwoChildren => false,
    };
  (sl<RenewalRemoteDataSource>() as FixtureRenewalDataSource)
    ..autoRenew = true
    ..childAutoRenew = true
    ..priceChangeAnswered = false
    ..childPriceAnswered = false;
  (sl<ActivationRemoteDataSource>() as FixtureActivationDataSource)
    ..outcome = ActivationOutcome.booked
    ..processingReads = 0
    ..autoRenew = true;
  sl<SubscribeDraft>().reset();
  sl<AppPreferencesCubit>().setInterfaceMode(
    account == SampleAccount.kidsChild ? InterfaceMode.kids : InterfaceMode.pro,
  );
}
