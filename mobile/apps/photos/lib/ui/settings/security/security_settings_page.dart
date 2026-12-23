import "dart:async";

import "package:ente_account_settings/account_settings.dart";
import "package:ente_components/ente_components.dart";
import "package:ente_lock_screen/local_authentication_service.dart";
import "package:ente_lock_screen/ui/lock_screen_options.dart";
import "package:ente_strings/ente_strings.dart";
import "package:local_auth/local_auth.dart";
import "package:logging/logging.dart";
import "package:material_ui/material_ui.dart";
import "package:photos/core/configuration.dart";
import "package:photos/core/error-reporting/super_logging.dart";
import "package:photos/core/event_bus.dart";
import "package:photos/events/user_details_changed_event.dart";
import "package:photos/service_locator.dart";
import "package:photos/services/account/user_service.dart";
import "package:photos/ui/notification/toast.dart";
import 'package:photos/ui/savini/savini_l10n.dart';
import 'package:photos/ui/savini/savini_ui.dart';
import "package:photos/utils/dialog_util.dart";

class SecuritySettingsPage extends StatefulWidget {
  const SecuritySettingsPage({super.key});

  @override
  State<SecuritySettingsPage> createState() => _SecuritySettingsPageState();
}

class _SecuritySettingsPageState extends State<SecuritySettingsPage> {
  final _config = Configuration.instance;
  late StreamSubscription<UserDetailsChangedEvent> _userDetailsChangedEvent;
  late Future<bool?> _twoFactorStatus;
  final Logger _logger = Logger("SecuritySettingsPage");

  @override
  void initState() {
    super.initState();
    _userDetailsChangedEvent = Bus.instance
        .on<UserDetailsChangedEvent>()
        .listen((event) async {
          final status = await _twoFactorStatus;
          if (!mounted) return;
          setState(() {
            if (status == null) _twoFactorStatus = _refreshSecurityDetails();
          });
        });
    _twoFactorStatus = _refreshSecurityDetails();
  }

  @override
  void dispose() {
    _userDetailsChangedEvent.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.strings;
    final showAccountSecurity =
        _config.hasConfiguredAccount() && !isLocalGalleryMode;

    Widget row(
      IconData icon,
      String label, {
      Widget? trailing,
      VoidCallback? onTap,
    }) => ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Icon(icon, color: saviniPrimary),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: saviniInk(context),
        ),
      ),
      trailing:
          trailing ?? Icon(Icons.chevron_right, color: saviniInk(context)),
      onTap: onTap,
    );
    Widget card(List<Widget> children) => Material(
      color: saviniCardColor(context),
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
          SaviniTitle(l10n.security),
          const SizedBox(height: 24),
          const SaviniBadge(Icons.shield_outlined),
          const SizedBox(height: 24),
          if (showAccountSecurity) ...[
            card([
              row(
                Icons.phone_android,
                l10n.twofactor,
                trailing: _buildTwoFactorControl(),
              ),
              row(
                Icons.mark_email_read_outlined,
                l10n.emailVerificationToggle,
                trailing: ToggleSwitchComponent.async(
                  value: () => UserService.instance.hasEmailMFAEnabled(),
                  onChanged: () => _onEmailMFAToggle(context),
                ),
              ),
            ]),
            const SizedBox(height: 16),
          ],
          card([
            row(
              Icons.lock_outline,
              l10n.appLock,
              onTap: () => _onAppLockTap(context),
            ),
            row(
              Icons.bug_report_outlined,
              l10n.crashReporting,
              trailing: ToggleSwitchComponent.async(
                value: () => SuperLogging.shouldReportCrashes(),
                onChanged: () async {
                  await SuperLogging.setShouldReportCrashes(
                    !SuperLogging.shouldReportCrashes(),
                  );
                  if (mounted) {
                    setState(() {});
                  }
                },
              ),
            ),
            if (showAccountSecurity)
              row(
                Icons.devices_outlined,
                l10n.activeSessions,
                onTap: () => _onActiveSessionsTap(context),
              ),
          ]),
        ],
      ),
    );
  }

  Widget _buildTwoFactorControl() {
    return FutureBuilder<bool?>(
      future: _twoFactorStatus,
      builder: (context, snapshot) {
        final done = snapshot.connectionState == ConnectionState.done;
        if (done && snapshot.hasData) {
          return ToggleSwitchComponent.async(
            value: () => UserService.instance.hasEnabledTwoFactor() == true,
            onChanged: () => _onTwoFactorToggle(context),
          );
        }
        final cached = UserService.instance.hasEnabledTwoFactor();
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (done)
              IconButton(
                tooltip: context.strings.retry,
                icon: const Icon(Icons.refresh),
                onPressed: () {
                  setState(() {
                    _twoFactorStatus = _refreshSecurityDetails();
                  });
                },
              ),
            if (cached != null)
              ToggleSwitchComponent(
                selected: cached,
                onChanged: null,
                showStateIcon: true,
              )
            else if (!done)
              const LoadingComponent(size: LoadingComponentSize.small),
          ],
        );
      },
    );
  }

  Future<bool?> _refreshSecurityDetails() async {
    if (!_config.hasConfiguredAccount() || isLocalGalleryMode) {
      return null;
    }
    try {
      final details = await UserService.instance.getUserDetails();
      return details.profileData?.isTwoFactorEnabled;
    } catch (e, s) {
      _logger.warning("failed to refresh security details", e, s);
      return null;
    }
  }

  Future<void> _onTwoFactorToggle(BuildContext context) async {
    final completer = Completer();
    final hasAuthenticated = await LocalAuthenticationService.instance
        .requestLocalAuthentication(
          context,
          context.strings.authToConfigureTwofactorAuthentication,
        );
    final isTwoFactorEnabled =
        UserService.instance.hasEnabledTwoFactor() == true;
    if (hasAuthenticated) {
      if (isTwoFactorEnabled) {
        await _disableTwoFactor();
        completer.isCompleted ? null : completer.complete();
      } else {
        if (!context.mounted) return;
        await UserService.instance.setupTwoFactor(context, completer);
      }
      return completer.future;
    }
  }

  Future<void> _disableTwoFactor() async {
    final l10n = context.strings;
    await showBottomSheetComponent<void>(
      context: context,
      builder: (sheetContext) => BottomSheetComponent(
        title: l10n.disableTwofactor,
        message: l10n.confirm2FADisable,
        illustration: Image.asset("assets/warning-grey.png"),
        actions: [
          ButtonComponent(
            label: l10n.yes,
            variant: ButtonComponentVariant.critical,
            onTap: () async {
              await UserService.instance.disableTwoFactor(context);
              if (sheetContext.mounted) {
                Navigator.of(sheetContext).pop();
              }
            },
          ),
        ],
      ),
    );
  }

  Future<void> _onEmailMFAToggle(BuildContext context) async {
    final hasAuthenticated = await LocalAuthenticationService.instance
        .requestLocalAuthentication(
          context,
          context.strings.authToChangeEmailVerificationSetting,
        );
    final isEmailMFAEnabled = UserService.instance.hasEmailMFAEnabled();
    if (hasAuthenticated) {
      await _updateEmailMFA(!isEmailMFAEnabled);
    }
  }

  Future<void> _updateEmailMFA(bool isEnabled) async {
    try {
      await setEmailVerification(context, isEnabled);
    } catch (e) {
      if (!mounted) return;
      showToast(context, context.strings.somethingWentWrong);
    }
  }

  Future<void> _onAppLockTap(BuildContext context) async {
    if (await LocalAuthentication().isDeviceSupported()) {
      if (!context.mounted) return;
      final result = await LocalAuthenticationService.instance
          .requestLocalAuthentication(
            context,
            context.strings.authToChangeLockscreenSetting,
            useDebugAuthCache: false,
          );
      if (result) {
        if (!context.mounted) return;
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (BuildContext context) {
              return const LockScreenOptions();
            },
          ),
        );
      }
    } else {
      if (!context.mounted) return;
      await showErrorDialog(
        context,
        context.strings.noSystemLockFound,
        context.tr(
          "Pour verrouiller l'application, ajoutez d'abord un code de verrouillage dans les réglages du téléphone.",
          "To enable app lock, first set a screen lock in your phone settings.",
          "لقفل التطبيق، أضف أولاً قفل شاشة في إعدادات الهاتف.",
        ),
      );
    }
  }

  Future<void> _onActiveSessionsTap(BuildContext context) async {
    final hasAuthenticated = await LocalAuthenticationService.instance
        .requestLocalAuthentication(
          context,
          context.strings.authToViewYourActiveSessions,
        );
    if (hasAuthenticated) {
      if (!context.mounted) return;
      unawaited(
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (BuildContext context) {
              return const ActiveSessionsPage();
            },
          ),
        ),
      );
    }
  }
}
