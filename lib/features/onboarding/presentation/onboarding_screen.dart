import 'dart:async';

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/widgets/context_format.dart';
import 'cubits/onboarding_cubit.dart';

part 'items/onboarding_float.dart';
part 'items/onboarding_footer.dart';
part 'items/onboarding_page.dart';
part 'items/onboarding_slide.dart';
part 'items/onboarding_top_bar.dart';

/// UX-ONBOARDING-001 · /onboarding: three welcome pages shown once, before
/// sign-in. Skip or Start marks them seen on this device and opens sign-in.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pages = PageController();
  final _onboarding = sl<OnboardingCubit>();
  var _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await _onboarding.complete();
    if (mounted) context.go(AppRoute.auth);
  }

  void _next(int count) {
    if (_index >= count - 1) {
      unawaited(_finish());
      return;
    }
    // Reduced motion: jump instead of sliding.
    final duration = context.motion.slideExit;
    if (duration == Duration.zero) {
      _pages.jumpToPage(_index + 1);
      return;
    }
    unawaited(
      _pages.nextPage(duration: duration, curve: UsaydMotion.standardCurve),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final slides = _OnboardingSlide.all(context);
    final last = _index == slides.length - 1;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: c.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        key: const ValueKey('screen-UX-ONBOARDING-001'),
        backgroundColor: c.bgPage,
        body: SafeArea(
          child: Column(
            children: [
              _OnboardingTopBar(onSkip: last ? null : _finish),
              Expanded(
                child: PageView(
                  controller: _pages,
                  onPageChanged: (i) {
                    unawaited(HapticFeedback.selectionClick());
                    setState(() => _index = i);
                  },
                  children: [
                    for (var i = 0; i < slides.length; i++)
                      _OnboardingPage(
                        slide: slides[i],
                        index: i,
                        pager: _pages,
                      ),
                  ],
                ),
              ),
              _OnboardingFooter(
                index: _index,
                count: slides.length,
                last: last,
                onNext: () => _next(slides.length),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
