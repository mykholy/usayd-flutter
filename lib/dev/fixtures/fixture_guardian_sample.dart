import '../../features/guardian/domain/entities/guardian_entities.dart';
import 'fixture_time.dart';

/// The sample guardian's children: Omar has two consents on record, Mariam
/// none yet.
List<GuardianChild> sampleGuardianChildren() => [
  const GuardianChild(
    id: 'c1',
    name: 'Omar',
    consents: [
      ConsentReceipt(
        id: 'r-lessons',
        purpose: ConsentPurpose.lessons,
        state: ConsentState.approved,
        policyVersion: '2026-11',
      ),
      ConsentReceipt(
        id: 'r-recording',
        purpose: ConsentPurpose.recording,
        state: ConsentState.approved,
        policyVersion: '2026-11',
      ),
    ],
  ),
  const GuardianChild(id: 'c2', name: 'Mariam'),
];

/// “guardian@mail.com” → “g***@mail.com”; “+966501234567” → “+96*****4567”.
String maskContact(String contact) {
  final at = contact.indexOf('@');
  if (at > 0) return '${contact[0]}***${contact.substring(at)}';
  if (contact.length <= 6) return '***';
  return '${contact.substring(0, 3)}***${contact.substring(contact.length - 4)}';
}

/// The invitation the sample guardian's link opens, in [state].
GuardianInvitation sampleInvitation(FixtureTime time, InvitationState state) =>
    GuardianInvitation(
      id: 'inv-1',
      state: state,
      expiresUtc: time.dayUtc(5, 9),
      childName: 'Omar',
      purposes: ConsentPurpose.values,
      policyVersions: {for (final p in ConsentPurpose.values) p: '2026-11'},
    );
