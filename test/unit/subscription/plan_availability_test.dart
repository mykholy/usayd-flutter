import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/subscription_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/data/repositories/subscription_repository_impl.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/subscription_entities.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/plan_sheet_view_model.dart';

PlanSheetViewModel _vm({bool checkout = true}) => PlanSheetViewModel(
  repository: const SubscriptionRepositoryImpl(
    PendingSubscriptionRemoteDataSource(),
  ),
  flags: FeatureFlags(checkoutV1: checkout),
  draft: SubscribeDraft(),
);

void main() {
  const served = PlanCatalog(plans: []);
  const notServed = PlanCatalog(plans: [], countryServed: false);

  test('kids never see a price, even with checkout on', () {
    expect(
      _vm().availability(served, isChild: true, signedIn: true),
      PlanAvailability.guardian,
    );
  });

  test('checkout off hides prices', () {
    expect(
      _vm(checkout: false).availability(served, isChild: false, signedIn: true),
      PlanAvailability.soon,
    );
  });

  test('signed out, country not served, ready', () {
    final vm = _vm();
    expect(
      vm.availability(served, isChild: false, signedIn: false),
      PlanAvailability.signedOut,
    );
    expect(
      vm.availability(notServed, isChild: false, signedIn: true),
      PlanAvailability.countryNotServed,
    );
    expect(
      vm.availability(served, isChild: false, signedIn: true),
      PlanAvailability.ready,
    );
  });

  test('production binding is NOT_INTEGRATED, waitlist fails safe', () async {
    final vm = _vm();
    expect(await vm.notifyMe('a'), isFalse);
    expect(vm.notified.state.data, isFalse);
  });
}
