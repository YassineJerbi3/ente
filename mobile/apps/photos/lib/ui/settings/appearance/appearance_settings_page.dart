
import "package:adaptive_theme/adaptive_theme.dart";
import "package:ente_pure_utils/ente_pure_utils.dart";
import "package:ente_strings/ente_strings.dart";
import "package:ente_ui/components/settings/theme_selector.dart";
import "package:ente_ui/pages/language_selector_page.dart";
import "package:material_ui/material_ui.dart";
import "package:photos/app.dart";
import "package:photos/locale.dart";
import "package:photos/ui/settings/gallery_settings_screen.dart";
import 'package:photos/ui/savini/savini_l10n.dart';
import 'package:photos/ui/savini/savini_ui.dart';

class AppearanceSettingsPage extends StatefulWidget {
  const AppearanceSettingsPage({super.key});

  @override
  State<AppearanceSettingsPage> createState() => _AppearanceSettingsPageState();
}

class _AppearanceSettingsPageState extends State<AppearanceSettingsPage> {
  AdaptiveThemeMode? _currentThemeMode;

  @override
  void initState() {
    super.initState();
    AdaptiveTheme.getThemeMode().then((value) {
      _currentThemeMode = value ?? AdaptiveThemeMode.system;
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.strings;

    Widget card(List<Widget> children) => Material(
      color: saviniCardColor(context),
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
    Widget row(IconData icon, String label, VoidCallback onTap, bool? on) =>
        ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 6,
          ),
          leading: Icon(icon, color: saviniPrimary),
          title: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: saviniInk(context),
            ),
          ),
          trailing: on == null
              ? Icon(Icons.chevron_right, color: saviniInk(context))
              : on
              ? const Icon(Icons.check_circle, color: saviniPrimary)
              : null,
          onTap: onTap,
        );
    Widget theme(IconData icon, String label, AdaptiveThemeMode mode) => row(
      icon,
      label,
      () {
        AdaptiveTheme.of(context).setThemeMode(mode);
        setState(() => _currentThemeMode = mode);
      },
      _currentThemeMode == mode,
    );

    return Scaffold(
      backgroundColor: saviniBackground(context),
      appBar: saviniAppBar(context),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          SaviniTitle(l10n.appearance),
          const SizedBox(height: 24),
          card([
            theme(
              Icons.phone_android,
              context.tr("Système", "System", "النظام"),
              AdaptiveThemeMode.system,
            ),
            theme(
              Icons.light_mode_outlined,
              context.tr("Clair", "Light", "فاتح"),
              AdaptiveThemeMode.light,
            ),
            theme(
              Icons.dark_mode_outlined,
              context.tr("Sombre", "Dark", "داكن"),
              AdaptiveThemeMode.dark,
            ),
          ]),
          const SizedBox(height: 16),
          card([
            row(
              Icons.translate,
              l10n.language,
              () => _onLanguageTap(context),
              null,
            ),
            row(
              Icons.photo_library_outlined,
              l10n.gallery,
              () => routeToPage(
                context,
                const GallerySettingsScreen(fromGalleryLayoutSettingsCTA: false),
              ),
              null,
            ),
          ]),
        ],
      ),
    );
  }

  Future<void> _onLanguageTap(BuildContext context) async {
    final locale = (await getLocale())!;
    if (!context.mounted) return;
    await routeToPage(
      context,
      LanguageSelectorPage(appSupportedLocales, (locale) async {
        await setLocale(locale);
        if (!context.mounted) return;
        EnteApp.setLocale(context, locale);
      }, locale),
    );
  }
}
