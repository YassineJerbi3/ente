import 'package:photos/ui/savini/savini_ui.dart';
import "package:ente_components/ente_components.dart";
import "package:ente_strings/ente_strings.dart";
import "package:material_ui/material_ui.dart";
import "package:photos/service_locator.dart";
import "package:photos/ui/settings/hide_shared_items_setting.dart";
import "package:photos/ui/viewer/gallery/gallery_layout_controls.dart";

class GallerySettingsScreen extends StatelessWidget {
  final bool fromGalleryLayoutSettingsCTA;
  const GallerySettingsScreen({
    super.key,
    required this.fromGalleryLayoutSettingsCTA,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: saviniBackground(context),
      appBar: saviniAppBar(context),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          SaviniTitle(context.strings.gallery),
          const SizedBox(height: 24),
        const GalleryLayoutControls(showHeading: true),
        if (!fromGalleryLayoutSettingsCTA && !isLocalGalleryMode) ...[
          const SizedBox(height: 8),
          const HideSharedItemsSetting(),
        ],
      ],
      ),
    );
  }
}
