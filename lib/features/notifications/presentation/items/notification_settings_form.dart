part of '../notification_settings_screen.dart';

/// Topics, the reminder time, push, quiet hours and Save.
class _SettingsForm extends StatelessWidget {
  const _SettingsForm({required this.options, required this.viewModel});

  final NotificationSettingsForm options;
  final NotificationSettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final kids = context.mode.isKids;
    final child = context.isChildAccount;
    final zone = context.watch<AppPreferencesCubit>().state.data.timezone;
    String clock(int minute) => context.fmt.time(
      // A time of day only: shown as is, with no zone shift.
      DateTime.utc(2026, 1, 1, minute ~/ 60, minute % 60),
      'UTC',
    );
    return BlocBuilder<
      GenericCubit<NotificationSettings?>,
      GenericCubitState<NotificationSettings?>
    >(
      bloc: viewModel.selection,
      builder: (context, state) {
        final s = state.data;
        if (s == null) return const SizedBox.shrink();
        final quiet = s.quietHours;
        // No chat in Kids mode (USYD-31); no marketing to a child.
        final topics = [
          for (final t in NotificationTopic.values)
            if (!(kids && t == NotificationTopic.teacherMessages) &&
                !(child && t == NotificationTopic.productNews))
              t,
        ];
        Widget time(String label, int value, ValueChanged<int> onChanged) =>
            UsaydSelectField<int>(
              label: label,
              value: value,
              onChanged: (v) => v == null ? null : onChanged(v),
              options: [
                for (var m = 0; m < 24 * 60; m += 30)
                  SelectOption(value: m, label: clock(m)),
              ],
            );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s16,
          children: [
            UsaydCard(
              child: Column(
                children: [
                  for (final (i, t) in topics.indexed)
                    _SwitchRow(
                      key: ValueKey('topic-${t.name}'),
                      title: l10n.notifTopic(t.name),
                      value: s.topics.contains(t),
                      divider: i < topics.length - 1,
                      onTap: () => viewModel.update(s.toggle(t)),
                    ),
                ],
              ),
            ),
            if (s.topics.contains(NotificationTopic.lessonReminders))
              UsaydSelectField<int>(
                label: l10n.notifLead,
                value: s.reminderLeadMinutes,
                onChanged: (v) =>
                    viewModel.update(s.copyWith(reminderLeadMinutes: v)),
                options: [
                  for (final m in options.reminderLeadOptions)
                    SelectOption(
                      value: m,
                      label: l10n.notifLeadMinutes(context.fmt.count(m)),
                    ),
                ],
              ),
            UsaydCard(
              child: Column(
                children: [
                  _SwitchRow(
                    key: const ValueKey('channel-push'),
                    title: l10n.notifPush,
                    value: s.push,
                    onTap: () => viewModel.update(s.copyWith(push: !s.push)),
                  ),
                  _SwitchRow(
                    key: const ValueKey('quiet-hours'),
                    title: l10n.notifQuiet,
                    subtitle: l10n.notifQuietZone(context.cityFor(zone)),
                    value: quiet.enabled,
                    divider: false,
                    onTap: () => viewModel.update(
                      s.copyWith(
                        quietHours: quiet.copyWith(enabled: !quiet.enabled),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (quiet.enabled) ...[
              time(
                l10n.notifQuietFrom,
                quiet.fromMinute,
                (v) => viewModel.update(
                  s.copyWith(quietHours: quiet.copyWith(fromMinute: v)),
                ),
              ),
              time(
                l10n.notifQuietTo,
                quiet.toMinute,
                (v) => viewModel.update(
                  s.copyWith(quietHours: quiet.copyWith(toMinute: v)),
                ),
              ),
              if (quiet.endsNextDay) InlineAlert(title: l10n.notifQuietNextDay),
              if (!quiet.valid)
                InlineAlert(tone: AlertTone.err, title: l10n.notifQuietSame),
            ],
            BlocBuilder<GenericCubit<bool?>, GenericCubitState<bool?>>(
              bloc: viewModel.saved,
              builder: (context, saved) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: UsaydSpace.s12,
                children: [
                  if (saved is GenericUpdatedState && saved.data == true)
                    InlineAlert(tone: AlertTone.ok, title: l10n.regionSaved),
                  if (saved is GenericErrorState)
                    InlineAlert(tone: AlertTone.err, title: l10n.notifFailed),
                  UsaydButton(
                    label: l10n.commonSave,
                    expand: true,
                    loading: saved is GenericLoadingState,
                    onPressed: quiet.valid
                        ? () => unawaited(viewModel.save())
                        : null,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// A row that reads and behaves as one switch.
class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    super.key,
    required this.title,
    required this.value,
    required this.onTap,
    this.subtitle,
    this.divider = true,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final VoidCallback onTap;
  final bool divider;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: ListRow(
      title: title,
      subtitle: subtitle,
      toggled: value,
      onTap: onTap,
      showDivider: divider,
      trailing: ExcludeSemantics(
        child: IgnorePointer(
          child: Switch(value: value, onChanged: (_) {}),
        ),
      ),
    ),
  );
}
