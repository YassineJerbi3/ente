import "package:ente_strings/ente_strings.dart";
import "package:material_ui/material_ui.dart";
import "package:photos/service_locator.dart";
import "package:photos/services/notification_service.dart";
import 'package:photos/ui/savini/savini_ui.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  bool _hasPermission = false;

  @override
  void initState() {
    super.initState();
    NotificationService.instance.hasGrantedPermissions().then((granted) {
      if (mounted && _hasPermission != granted) {
        setState(() => _hasPermission = granted);
      }
    });
  }

  Future<void> _toggleWithPermission(
    bool Function() getValue,
    Future<void> Function(bool value) setValue,
  ) async {
    final oldValue = _hasPermission && getValue();

    if (_hasPermission) {
      await setValue(!oldValue);
      if (mounted) setState(() {});
      return;
    }

    final granted = await NotificationService.instance.requestPermissions(
      context,
    );

    if (!granted) {
      return;
    }

    _hasPermission = true;
    await setValue(true);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.strings;
    final service = NotificationService.instance;
    final showOnlyOnThisDay = isLocalGalleryMode;

    Widget row(
      String title,
      String subtitle,
      bool Function() getValue,
      Future<void> Function(bool value) setValue,
    ) => SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      activeTrackColor: saviniPrimary,
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: saviniInk(context),
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 12,
          color: saviniInk(context).withValues(alpha: 0.6),
        ),
      ),
      value: _hasPermission && getValue(),
      onChanged: (_) => _toggleWithPermission(getValue, setValue).ignore(),
    );

    return Scaffold(
      backgroundColor: saviniBackground(context),
      appBar: saviniAppBar(context),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          SaviniTitle(l10n.notifications),
          const SizedBox(height: 24),
          const SaviniBadge(Icons.notifications_none),
          const SizedBox(height: 24),
          Material(
            color: saviniCardColor(context),
            borderRadius: BorderRadius.circular(22),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                if (!showOnlyOnThisDay) ...[
                  row(
                    l10n.sharedPhotoNotifications,
                    l10n.sharedPhotoNotificationsExplanation,
                    service.shouldShowNotificationsForSharedPhotosAndAlbums,
                    service.setShouldShowNotificationsForSharedPhotosAndAlbums,
                  ),
                  row(
                    l10n.socialNotifications,
                    l10n.socialNotificationsExplanation,
                    service.shouldShowSocialNotifications,
                    service.setShouldShowSocialNotifications,
                  ),
                ],
                row(
                  l10n.onThisDayMemories,
                  l10n.onThisDayNotificationExplanation,
                  () => localSettings.isOnThisDayNotificationsEnabled,
                  memoriesCacheService.setOnThisDayNotifications,
                ),
                if (!showOnlyOnThisDay)
                  row(
                    l10n.birthdays,
                    l10n.receiveRemindersOnBirthdays,
                    () => localSettings.birthdayNotificationsEnabled,
                    memoriesCacheService.setBirthdayNotifications,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
