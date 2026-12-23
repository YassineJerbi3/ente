import 'package:photos/ui/savini/savini_l10n.dart';
import "dart:async";

import "package:ente_components/ente_components.dart";
import "package:ente_pure_utils/ente_pure_utils.dart";
import "package:ente_strings/ente_strings.dart";
import "package:ente_ui/pages/language_selector_page.dart";
import "package:flutter/foundation.dart";
import 'package:material_ui/material_ui.dart';
import "package:photos/app.dart";
import 'package:photos/core/configuration.dart';
import "package:photos/locale.dart";
import "package:photos/service_locator.dart";
import 'package:photos/ui/account/email_entry_page.dart';
import 'package:photos/ui/account/login_page.dart';
import 'package:photos/ui/account/password_reentry_page.dart';
import 'package:photos/ui/components/buttons/button_widget.dart';
import 'package:photos/ui/components/dialog_widget.dart';
import 'package:photos/ui/components/models/button_type.dart';
import 'package:photos/ui/payment/subscription.dart';
import "package:photos/ui/settings/developer_settings_tap_area.dart";
import "package:photos/ui/settings/developer_settings_widget.dart";

class LandingPageWidget extends StatefulWidget {
  const LandingPageWidget({required this.onStartWithoutAccount, super.key});
  final VoidCallback onStartWithoutAccount;

  @override
  State<LandingPageWidget> createState() => _LandingPageWidgetState();
}

class _LandingPageWidgetState extends State<LandingPageWidget> {

  static const _primary = Color(0xFF5B3DF5);
  static const _ink = Color(0xFF14112B);

  final _pages = PageController();
  int _page = 0;

  @override
  void initState() {
    super.initState();
    Future(_showAutoLogoutDialogIfRequired);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _page == 2;
    return Theme(
      data: ComponentTheme.lightTheme(app: ComponentApp.photos),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: DeveloperSettingsTapArea(
            onSettingsChanged: () => setState(() {}),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  Expanded(
                    child: PageView(
                      controller: _pages,
                      onPageChanged: (i) => setState(() => _page = i),
                      children: [
                        _slide(
                          const Icon(Icons.cloud_upload_rounded, size: 140, color: _primary),
                          context.tr("Sauvegarde automatique", "Automatic backup", "نسخ احتياطي تلقائي"),
                          context.tr("Ne perdez plus jamais vos souvenirs.", "Never lose your memories.", "لا تفقد ذكرياتك أبداً."),
                        ),
                        _slide(
                          const Icon(Icons.devices_rounded, size: 140, color: _primary),
                          context.tr("Tous vos appareils", "All your devices", "كل أجهزتك"),
                          context.tr("Téléphone, tablette, ordinateur.", "Phone, tablet, computer.", "هاتف، لوحة، حاسوب."),
                        ),
                        _slide(
                          Image.asset("assets/savini_logo.png", width: 140),
                          "Savini",
                          context.tr("Vos souvenirs, bien gardés.", "Your memories, well kept.", "ذكرياتك في أمان."),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      3,
                      (i) => Container(
                        width: 9,
                        height: 9,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == _page ? _primary : const Color(0xFFDCD6FB),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (!isLast)
                    _button(context.tr("Suivant", "Next", "التالي"), () {
                      _pages.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      );
                    })
                  else ...[
                    _button(
                      context.strings.logInLabel,
                      () => _navigateToAccount(const LoginPage()),
                    ),
                    TextButton(
                      onPressed: () => _navigateToAccount(const EmailEntryPage()),
                      child: Text(
                        context.strings.createMyAccount,
                        style: TextStyles.body.copyWith(color: _primary),
                      ),
                    ),
                    if (localSettings.showLocalGalleryModeOption)
                      TextButton(
                        onPressed: _navigateWithoutAccount,
                        child: Text(
                          context.strings.continueWithoutAccount,
                          style: TextStyles.body.copyWith(color: _ink),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _slide(Widget art, String title, String text) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          children: [
            art,
            const SizedBox(height: 40),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: TextStyles.outfitFontFamily,
                package: TextStyles.fontPackage,
                fontWeight: FontWeight.w800,
                fontSize: 28,
                color: _ink,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyles.body.copyWith(color: _ink),
            ),
          ],
        ),
      ),
    );
  }

  Widget _button(String label, VoidCallback onTap) {
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          backgroundColor: _primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: const StadiumBorder(),
        ),
        child: Text(label, style: TextStyles.body.copyWith(color: Colors.white)),
      ),
    );
  }

  Widget _buildDebugLanguageButton() {
    return GestureDetector(
      child: const Align(
        alignment: Alignment.topRight,
        child: Padding(
          padding: EdgeInsets.only(right: 16),
          child: Text("Lang", style: TextStyle(color: Colors.black54)),
        ),
      ),
      onTap: () async {
        final locale = (await getLocale())!;
        if (!mounted) return;
        unawaited(
          routeToPage(
            context,
            LanguageSelectorPage(appSupportedLocales, (locale) async {
              await setLocale(locale);
              if (!mounted) return;
              EnteApp.setLocale(context, locale);
              unawaited(StringsLocalizations.delegate.load(locale));
            }, locale),
          ).then((value) {
            if (!mounted) return;
            setState(() {});
          }),
        );
      },
    );
  }

  void _navigateWithoutAccount() {
    widget.onStartWithoutAccount();
  }

  void _navigateToAccount(Widget entryPage) {
    updateService.hideChangeLog().ignore();
    final config = Configuration.instance;
    Widget page = entryPage;
    if (config.hasEncryptedToken() && config.getKeyAttributes() != null) {
      page = config.getKey() == null
          ? const PasswordReentryPage()
          : getSubscriptionPage(isOnBoarding: true);
    }
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  Future<void> _showAutoLogoutDialogIfRequired() async {
    final bool autoLogout = Configuration.instance.showAutoLogoutDialog();
    if (autoLogout) {
      final result = await showDialogWidget(
        context: context,
        title: context.strings.pleaseLoginAgain,
        body: context.strings.autoLogoutMessage,
        buttons: [
          ButtonWidget(
            buttonType: ButtonType.neutral,
            buttonAction: ButtonAction.first,
            labelText: context.strings.ok,
            isInAlert: true,
          ),
        ],
      );
      Configuration.instance.clearAutoLogoutFlag().ignore();
      if (result?.action != null && result!.action == ButtonAction.first) {
        _navigateToAccount(const LoginPage());
      }
    }
  }
}
