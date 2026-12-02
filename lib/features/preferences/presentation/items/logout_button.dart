part of '../account_screen.dart';

/// Log out after confirmation; clears tokens and cache on this device.
class _LogoutButton extends StatelessWidget {
  const _LogoutButton();

  Future<void> _logout(BuildContext context) async {
    final l10n = context.l10n;
    final session = context.read<SessionCubit>();
    final ok = await ConfirmDialog.show(
      context,
      title: l10n.accountLogout,
      body: l10n.accountLogoutConfirm,
      confirmLabel: l10n.accountLogout,
      destructive: true,
    );
    if (ok) await session.signOut();
  }

  @override
  Widget build(BuildContext context) => UsaydButton(
    label: context.l10n.accountLogout,
    icon: UsaydIcons.logOut,
    variant: UsaydButtonVariant.secondary,
    expand: true,
    onPressed: () => _logout(context),
  );
}
