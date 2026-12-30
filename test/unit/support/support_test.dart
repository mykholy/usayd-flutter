import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_support_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_time.dart';
import 'package:usayd_flutter/features/support/data/datasources/support_remote_data_source.dart';
import 'package:usayd_flutter/features/support/domain/entities/support_entities.dart';
import 'package:usayd_flutter/features/support/domain/faq_search.dart';

FixtureSupportDataSource _server() => FixtureSupportDataSource(
  FixtureScenario(),
  const FixtureTime(SystemClock()),
);

void main() {
  test('search matches the question in the reader’s language', () async {
    final faq = await _server().getFaq();
    expect(
      searchFaq(faq, languageCode: 'en', query: 'INVOICES').single.id,
      'f2',
    );
    expect(
      searchFaq(faq, languageCode: 'ar', query: 'فواتيري').single.id,
      'f2',
    );
    expect(
      searchFaq(faq, languageCode: 'en', category: SupportCategory.kids),
      hasLength(1),
    );
  });

  test('a retry never opens two tickets or sends a reply twice', () async {
    final server = _server();
    Future<SupportTicket> create() => server.create(
      category: SupportCategory.account,
      subject: 's',
      message: 'm',
      idempotencyKey: 'k1',
    );
    expect((await create()).id, (await create()).id);
    expect(await server.getTickets(), hasLength(2));
    for (var i = 0; i < 2; i++) {
      await server.reply(
        ticketId: 'ticket-1',
        message: 'yes',
        idempotencyKey: 'k2',
      );
    }
    expect((await server.getTicket('ticket-1')).messages, hasLength(3));
  });

  test('production reports that nothing is integrated, flag off', () {
    expect(const FeatureFlags().supportV1, isFalse);
    expect(
      const PendingSupportRemoteDataSource().getFaq(),
      throwsA(isA<Failure>()),
    );
  });
}
