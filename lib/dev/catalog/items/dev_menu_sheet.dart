part of '../dev_menu.dart';

/// Dev sheet (English-only developer tool, not product UI).
class _DevMenuSheet extends StatelessWidget {
  const _DevMenuSheet({
    required this.onState,
    required this.onLessonNow,
    required this.onServerDown,
    required this.onAppStatus,
    required this.onAccount,
    required this.onClockMoved,
  });

  final ValueChanged<FixtureState> onState;

  /// Moves the sample next lesson into the join window (slide-to-join).
  final ValueChanged<bool> onLessonNow;

  /// Simulates a network whose server does not answer (connection strip).
  final ValueChanged<bool> onServerDown;

  /// Sample app status: normal, optional/force update, maintenance.
  final ValueChanged<AppStatusScenario> onAppStatus;

  final ValueChanged<SampleAccount> onAccount;

  final VoidCallback onClockMoved;

  @override
  Widget build(BuildContext context) {
    final prefs = sl<AppPreferencesCubit>();
    final scenario = sl<FixtureScenario>();
    final toasts = sl<ToastController>();
    final l10n = context.l10n;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 360),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(UsaydSpace.gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s12,
          children: [
            Text('Screen state (sample data)', style: context.type.title),
            Wrap(
              spacing: UsaydSpace.s8,
              runSpacing: UsaydSpace.s8,
              children: [
                for (final s in FixtureState.values)
                  ChoiceChip(
                    label: Text(s.name),
                    selected: scenario.value == s,
                    onSelected: (_) {
                      onState(s);
                    },
                  ),
              ],
            ),
            FilterChip(
              label: const Text('Lesson starting now (slide to join)'),
              selected: scenario.lessonNow,
              onSelected: onLessonNow,
            ),
            _DevMenuJourney(onAccount: onAccount, onClockMoved: onClockMoved),
            Text('Connection strip', style: context.type.title),
            Text(
              'The offline state above simulates “no network”. Airplane '
              'mode shows the strip for real.',
              style: context.type.bodyS,
            ),
            FilterChip(
              label: const Text('Server unreachable'),
              selected: scenario.serverDown,
              onSelected: onServerDown,
            ),
            Text('App status (dashboard)', style: context.type.title),
            Wrap(
              spacing: UsaydSpace.s8,
              runSpacing: UsaydSpace.s8,
              children: [
                for (final a in AppStatusScenario.values)
                  ChoiceChip(
                    label: Text(a.name),
                    selected: scenario.appStatus == a,
                    onSelected: (_) => onAppStatus(a),
                  ),
              ],
            ),
            Text('Toasts', style: context.type.title),
            Wrap(
              spacing: UsaydSpace.s8,
              runSpacing: UsaydSpace.s8,
              children: [
                ActionChip(
                  label: const Text('success'),
                  onPressed: () => toasts.success(l10n.reportPublished),
                ),
                ActionChip(
                  label: const Text('info'),
                  onPressed: () => toasts.info(l10n.connectionRestored),
                ),
                ActionChip(
                  label: const Text('warning'),
                  onPressed: () => toasts.warning(
                    l10n.connectionUnreachable,
                    message: l10n.stateOfflineBodyLearner,
                  ),
                ),
                ActionChip(
                  label: const Text('error + retry'),
                  onPressed: () => toasts.show(
                    ToastMessage(
                      tone: ToastTone.error,
                      title: l10n.stateErrorTitle,
                      message: l10n.stateErrorBody('E-500'),
                      actionLabel: l10n.stateRetry,
                      onAction: () => toasts.success(l10n.stateSaved),
                    ),
                  ),
                ),
              ],
            ),
            Text('Crash reporting', style: context.type.title),
            Text(
              Telemetry.isCollecting
                  ? 'Crashlytics is collecting for this build.'
                  : 'Crashlytics is off (no Firebase config, or a debug run '
                        'without USAYD_TELEMETRY_IN_DEBUG).',
              style: context.type.bodyS,
            ),
            Wrap(
              spacing: UsaydSpace.s8,
              runSpacing: UsaydSpace.s8,
              children: [
                ActionChip(
                  label: const Text('Send test error'),
                  onPressed: Telemetry.isCollecting
                      ? () => reportUnexpectedError(
                          StateError('Crashlytics test error (dev menu)'),
                          StackTrace.current,
                        )
                      : null,
                ),
                ActionChip(
                  label: const Text('Force test crash'),
                  onPressed: Telemetry.isCollecting
                      ? Telemetry.testCrash
                      : null,
                ),
              ],
            ),
            Text('Language · theme · style', style: context.type.title),
            BlocBuilder<
              AppPreferencesCubit,
              GenericCubitState<UserPreferences>
            >(
              bloc: prefs,
              builder: (context, _) {
                final p = prefs.state.data;
                return Wrap(
                  spacing: UsaydSpace.s8,
                  runSpacing: UsaydSpace.s8,
                  children: [
                    for (final l in AppLocale.values)
                      ChoiceChip(
                        label: Text(l.name),
                        selected: p.locale == l,
                        onSelected: (_) => prefs.setLocale(l),
                      ),
                    for (final m in ThemeMode.values)
                      ChoiceChip(
                        label: Text(m.name),
                        selected: p.themeMode == m,
                        onSelected: (_) => prefs.setThemeMode(m),
                      ),
                    for (final m in InterfaceMode.values)
                      ChoiceChip(
                        label: Text(m.name),
                        selected: p.interfaceMode == m,
                        onSelected: (_) => prefs.setInterfaceMode(m),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
