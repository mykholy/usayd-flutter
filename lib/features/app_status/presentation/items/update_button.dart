part of '../app_gate_screen.dart';

/// “Update now”: opens the store page, or explains why it cannot.
class _UpdateButton extends StatelessWidget {
  const _UpdateButton({required this.storeUrl, this.size, this.onOpened});

  final String? storeUrl;
  final UsaydButtonSize? size;

  /// After the store opened (the optional sheet closes).
  final VoidCallback? onOpened;

  @override
  Widget build(BuildContext context) {
    final page = storePage(storeUrl, sl<AppBuildInfo>());
    return UsaydButton(
      label: context.l10n.gateUpdateAction,
      onPressed: page == null
          ? null
          : () async {
              if (await sl<StoreLauncher>().open(page)) onOpened?.call();
            },
      disabledReason: page == null ? context.l10n.gateNoStoreLink : null,
      variant: UsaydButtonVariant.accent,
      size: size ?? UsaydButtonSize.lg,
      icon: UsaydIcons.download,
      expand: true,
    );
  }
}
