import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/app/router/route_guard.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/contracts/user_profile.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/features/auth/presentation/cubits/session_cubit.dart';

UserProfile _user({
  String role = 'learner',
  String status = 'active',
  bool minor = false,
}) => UserProfile(
  id: 1,
  name: 'n',
  email: 'e',
  locale: 'ar',
  country: 'SA',
  timezone: 'Asia/Riyadh',
  status: status,
  role: role,
  isMinor: minor,
);

SessionValue _in([UserProfile? u]) =>
    SessionValue(status: SessionStatus.signedIn, user: u ?? _user());

String? _eval(
  String loc,
  SessionValue s, [
  InterfaceMode mode = InterfaceMode.pro,
]) => RouteGuard.evaluate(loc, s, mode: mode);

void main() {
  group('bootstrapping and signed out', () {
    test('bootstrapping always shows the splash', () {
      expect(_eval(AppRoute.home, const SessionValue()), AppRoute.splash);
      expect(_eval(AppRoute.splash, const SessionValue()), isNull);
    });

    test('signed out: auth and web fallbacks are public, the rest → /auth', () {
      const out = SessionValue(status: SessionStatus.signedOut);
      expect(_eval(AppRoute.auth, out), isNull);
      expect(_eval(AppRoute.web(WebDestination.passwordRecovery), out), isNull);
      expect(_eval(AppRoute.home, out), AppRoute.auth);
      expect(_eval(AppRoute.splash, out), AppRoute.auth);
    });
  });

  group('signed in', () {
    test('fails closed for a missing profile or inactive account', () {
      const noUser = SessionValue(status: SessionStatus.signedIn);
      expect(_eval(AppRoute.home, noUser), AppRoute.auth);
      expect(
        _eval(AppRoute.home, _in(_user(status: 'suspended'))),
        AppRoute.auth,
      );
      expect(
        _eval(AppRoute.auth, _in(_user(status: 'suspended'))),
        isNull,
        reason: 'no redirect loop',
      );
    });

    test('splash and auth redirect to the role / mode home', () {
      expect(_eval(AppRoute.splash, _in()), AppRoute.home);
      expect(
        _eval(AppRoute.auth, _in(), InterfaceMode.kids),
        AppRoute.kidsToday,
      );
      expect(
        _eval(AppRoute.splash, _in(_user(role: 'teacher'))),
        AppRoute.teacher,
      );
    });

    test('teacher routes are teacher-only; teachers stay in their shell', () {
      expect(_eval(AppRoute.teacher, _in()), AppRoute.home);
      final teacher = _in(_user(role: 'teacher'));
      expect(_eval(AppRoute.teacher, teacher), isNull);
      expect(_eval(AppRoute.home, teacher), AppRoute.teacher);
    });

    test(
      'learner shells follow the saved mode (Kids never reaches challenges)',
      () {
        expect(
          _eval(AppRoute.competition, _in(), InterfaceMode.kids),
          AppRoute.kidsToday,
        );
        expect(_eval(AppRoute.kidsToday, _in()), AppRoute.home);
      },
    );

    test('shared routes are allowed in every mode', () {
      for (final m in InterfaceMode.values) {
        expect(_eval(AppRoute.classroom('x'), _in(), m), isNull);
        expect(_eval(AppRoute.appStyle, _in(), m), isNull);
        expect(_eval(AppRoute.region, _in(), m), isNull);
      }
    });
  });

  test('kids_mode flag off → Professional for everyone', () {
    expect(
      RouteGuard.effectiveMode(InterfaceMode.kids, false),
      InterfaceMode.pro,
    );
    expect(
      RouteGuard.effectiveMode(InterfaceMode.kids, true),
      InterfaceMode.kids,
    );
  });

  test('support destination per role / mode (D-38)', () {
    expect(RouteGuard.supportFor(_in(), InterfaceMode.pro), AppRoute.settings);
    expect(RouteGuard.supportFor(_in(), InterfaceMode.kids), AppRoute.kidsMe);
    expect(
      RouteGuard.supportFor(_in(_user(role: 'teacher')), InterfaceMode.pro),
      AppRoute.teacherSettings,
    );
  });

  group('onboarding (signed out)', () {
    const out = SessionValue(status: SessionStatus.signedOut);
    String? eval(String loc, bool? onboarded) => RouteGuard.evaluate(
      loc,
      out,
      mode: InterfaceMode.pro,
      onboarded: onboarded,
    );

    test('waits on the splash while the flag loads', () {
      expect(eval(AppRoute.splash, null), isNull);
      expect(eval(AppRoute.auth, null), AppRoute.splash);
    });

    test('first time: every public route leads to the welcome pages', () {
      expect(eval(AppRoute.splash, false), AppRoute.onboarding);
      expect(eval(AppRoute.auth, false), AppRoute.onboarding);
      expect(eval(AppRoute.onboarding, false), isNull);
    });

    test('once seen: the welcome pages lead to sign-in', () {
      expect(eval(AppRoute.onboarding, true), AppRoute.auth);
      expect(eval(AppRoute.auth, true), isNull);
    });

    test('signed in: the welcome pages lead home', () {
      expect(
        RouteGuard.evaluate(
          AppRoute.onboarding,
          _in(),
          mode: InterfaceMode.pro,
          onboarded: false,
        ),
        AppRoute.home,
      );
    });
  });

  group('My subscription (USYD-779)', () {
    test('an adult learner in Professional reaches it', () {
      expect(_eval(AppRoute.billing, _in()), isNull);
    });

    test('Kids is sent to the Kids home', () {
      expect(
        _eval(AppRoute.billing, _in(), InterfaceMode.kids),
        AppRoute.kidsToday,
      );
    });

    test('a teacher is sent to the teacher home', () {
      final teacher = _in(_user(role: 'teacher'));
      expect(_eval(AppRoute.billing, teacher), AppRoute.teacher);
    });

    test('signed out goes to sign-in', () {
      expect(
        RouteGuard.evaluate(
          AppRoute.billing,
          const SessionValue(status: SessionStatus.signedOut),
          mode: InterfaceMode.pro,
        ),
        AppRoute.auth,
      );
    });
  });

  group('guardian link (USYD-783)', () {
    final link = AppRoute.guardianInvitation('t0k3n');

    test('signed out is sent to sign-in, never to the link', () {
      const out = SessionValue(status: SessionStatus.signedOut);
      expect(_eval(link, out), AppRoute.auth);
    });

    test('after sign-in the pending link wins over home, once delivered', () {
      for (final from in [AppRoute.auth, AppRoute.register, AppRoute.splash]) {
        expect(
          RouteGuard.evaluate(
            from,
            _in(),
            mode: InterfaceMode.pro,
            pendingLink: link,
          ),
          link,
        );
        expect(_eval(from, _in()), AppRoute.home);
      }
    });

    test('an adult learner may open it', () {
      expect(_eval(link, _in()), isNull);
    });

    test('a teacher, a Kids profile and a limited minor go home', () {
      expect(_eval(link, _in(_user(role: 'teacher'))), AppRoute.teacher);
      expect(_eval(link, _in(), InterfaceMode.kids), AppRoute.kidsToday);
      expect(_eval(link, _in(_user(minor: true))), AppRoute.home);
    });

    test('a child who is sent the pending link is still turned away', () {
      expect(
        RouteGuard.evaluate(
          AppRoute.auth,
          _in(),
          mode: InterfaceMode.kids,
          pendingLink: link,
        ),
        link,
      );
      expect(_eval(link, _in(), InterfaceMode.kids), AppRoute.kidsToday);
    });
  });
}
