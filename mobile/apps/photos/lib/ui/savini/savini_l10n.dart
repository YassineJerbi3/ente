import 'package:material_ui/material_ui.dart';

extension SaviniL10n on BuildContext {
  String tr(String fr, String en, String ar) =>
      switch (Localizations.localeOf(this).languageCode) {
        'ar' => ar,
        'en' => en,
        _ => fr,
      };
}
