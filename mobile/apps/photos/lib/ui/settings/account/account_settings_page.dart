import "dart:async";

import "package:ente_account_settings/account_settings.dart";
import "package:ente_crypto/ente_crypto.dart";
import "package:ente_lock_screen/local_authentication_service.dart";
import "package:ente_strings/ente_strings.dart";
import "package:material_ui/material_ui.dart";
import "package:photos/service_locator.dart";
import "package:photos/services/account/user_service.dart";
import "package:photos/ui/account/change_email_dialog.dart";
import "package:photos/ui/account/password_entry_page.dart";
import "package:photos/ui/account/recovery_key_page.dart";
import "package:photos/ui/payment/subscription.dart";
import "package:photos/utils/dialog_util.dart";
import 'package:photos/ui/savini/savini_ui.dart';

class AccountSettingsPage extends StatelessWidget {
  const AccountSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.strings;

    Widget row(
      IconData icon,
      String label,
      Future<void> Function(BuildContext) onTap, {
      Color? color,
    }) {
      final ink = color ?? saviniInk(context);
      return ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        leading: Icon(icon, color: color ?? saviniPrimary),
        title: Text(
          label,
          style: TextStyle(fontWeight: FontWeight.w600, color: ink),
        ),
        trailing: Icon(Icons.chevron_right, color: ink),
        onTap: () async => onTap(context),
      );
    }

    Widget card(List<Widget> children) => Material(
      color: saviniCardColor(context),
      elevation: 2,
      shadowColor: const Color(0x225B3DF5),
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );

    return Scaffold(
      backgroundColor: saviniBackground(context),
      appBar: saviniAppBar(context),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          SaviniTitle(l10n.account),
          const SizedBox(height: 20),
          card([
            row(
              Icons.credit_card_outlined,
              l10n.manageSubscription,
              _onManageSubscriptionTapped,
            ),
            row(Icons.mail_outline, l10n.changeEmail, _onChangeEmailTapped),
            row(
              Icons.lock_outline,
              l10n.changePassword,
              _onChangePasswordTapped,
            ),
            row(Icons.key_outlined, l10n.recoveryKey, _onRecoveryKeyTapped),
          ]),
          const SizedBox(height: 16),
          card([
            row(
              Icons.delete_outline,
              l10n.deleteAccount,
              _onDeleteAccountTapped,
              color: const Color(0xFFFF6B58),
            ),
          ]),
        ],
      ),
    );
  }

  Future<void> _onManageSubscriptionTapped(BuildContext context) async {
    try {
      final userDetails = await UserService.instance.getUserDetails();
      if (!context.mounted) {
        return;
      }
      final isFamilyMember =
          userDetails.isPartOfFamily() &&
          !(userDetails.currentFamilyMember()?.isAdmin ?? false);
      if (isFamilyMember) {
        await billingService.launchFamilyPortal(
          context,
          userDetails,
          refreshOnOpen: false,
        );
        return;
      }
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      await showGenericErrorDialog(context: context, error: error);
      return;
    }

    if (!context.mounted) {
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (BuildContext context) {
          return getSubscriptionPage();
        },
      ),
    );
  }

  Future<void> _onChangeEmailTapped(BuildContext context) async {
    final hasAuthenticated = await LocalAuthenticationService.instance
        .requestLocalAuthentication(
          context,
          context.strings.authToChangeYourEmail,
        );
    if (hasAuthenticated) {
      if (!context.mounted) return;
      unawaited(showChangeEmailBottomSheet(context));
    }
  }

  Future<void> _onChangePasswordTapped(BuildContext context) async {
    final hasAuthenticated = await LocalAuthenticationService.instance
        .requestLocalAuthentication(
          context,
          context.strings.authToChangeYourPassword,
        );
    if (hasAuthenticated) {
      if (!context.mounted) return;
      unawaited(
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (BuildContext context) {
              return const PasswordEntryPage(mode: PasswordEntryMode.update);
            },
          ),
        ),
      );
    }
  }

  Future<void> _onRecoveryKeyTapped(BuildContext context) async {
    final hasAuthenticated = await LocalAuthenticationService.instance
        .requestLocalAuthentication(
          context,
          context.strings.authToViewYourRecoveryKey,
        );
    if (hasAuthenticated) {
      String recoveryKey;
      try {
        if (!context.mounted) return;
        recoveryKey = await _getOrCreateRecoveryKey(context);
      } catch (e) {
        if (!context.mounted) return;
        await showGenericErrorDialog(context: context, error: e);
        return;
      }
      if (!context.mounted) return;
      unawaited(
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (BuildContext context) {
              return RecoveryKeyPage(
                recoveryKey,
                context.strings.ok,
                onDone: () {},
              );
            },
          ),
        ),
      );
    }
  }

  Future<String> _getOrCreateRecoveryKey(BuildContext context) async {
    return CryptoUtil.bin2hex(
      await UserService.instance.getOrCreateRecoveryKey(context),
    );
  }

  Future<void> _onDeleteAccountTapped(BuildContext context) async {
    final hasAuthenticated = await LocalAuthenticationService.instance
        .requestLocalAuthentication(
          context,
          context.strings.authToInitiateAccountDeletion,
        );
    if (!context.mounted || !hasAuthenticated) {
      return;
    }
    final deleted = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (BuildContext context) {
          return const DeleteAccountPage();
        },
      ),
    );
    if (deleted == true && context.mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }
}
