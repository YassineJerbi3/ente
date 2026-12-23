import "package:ente_components/hugeicons.dart";
import 'package:material_ui/material_ui.dart';
import 'package:photos/core/event_bus.dart';
import 'package:photos/events/tab_changed_event.dart';
import 'package:photos/models/home_tab.dart';
import 'package:photos/services/account/user_service.dart';
import 'package:photos/ui/components/buttons/icon_button_widget.dart';
import 'package:photos/ui/settings_page.dart';

class HomeHeaderWidget extends StatefulWidget {
  final Widget centerWidget;
  const HomeHeaderWidget({required this.centerWidget, super.key});

  @override
  State<HomeHeaderWidget> createState() => _HomeHeaderWidgetState();
}

class _HomeHeaderWidgetState extends State<HomeHeaderWidget> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
      child: Row(
        children: [
          Expanded(child: widget.centerWidget),
          IconButtonWidget(
            iconButtonType: IconButtonType.primary,
            iconWidget: const HugeIcon(icon: HugeIcons.strokeRoundedSearch01),
            onTap: () {
              Bus.instance.fire(
                TabChangedEvent(
                  searchTabIndex,
                  TabChangedEventSource.mlConsent,
                ),
              );
            },
          ),
          IconButtonWidget(
            iconButtonType: IconButtonType.primary,
            iconWidget: const HugeIcon(
              icon: HugeIcons.strokeRoundedSettings01,
            ),
            onTap: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SettingsPage(
                    emailNotifier: UserService.instance.emailValueNotifier,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
