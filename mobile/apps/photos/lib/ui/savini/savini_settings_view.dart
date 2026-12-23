import 'package:photos/ui/savini/savini_l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SaviniSettingsItem {
  const SaviniSettingsItem(this.icon, this.label, this.onTap);

  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

class SaviniSettingsView extends StatefulWidget {
  const SaviniSettingsView({
    super.key,
    required this.email,
    required this.main,
    required this.more,
    required this.onLogout,
  });

  final String email;
  final List<SaviniSettingsItem> main;
  final List<SaviniSettingsItem> more;
  final VoidCallback onLogout;

  @override
  State<SaviniSettingsView> createState() => _SaviniSettingsViewState();
}

class _SaviniSettingsViewState extends State<SaviniSettingsView> {
  static const _primary = Color(0xFF5B3DF5);
  String _name = "";

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      if (mounted) {
        setState(
          () => _name = prefs.getString("savini_name_${widget.email}") ?? "",
        );
      }
    });
  }

  Future<void> _editName() async {
    var typed = _name;
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr("Votre nom", "Your name", "اسمك")),
        content: TextFormField(
          initialValue: _name,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          onChanged: (value) => typed = value,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(context.tr("Annuler", "Cancel", "إلغاء")),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(typed.trim()),
            child: Text(context.tr("Enregistrer", "Save", "حفظ")),
          ),
        ],
      ),
    );
    if (name == null || !mounted) return;
    setState(() => _name = name);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("savini_name_${widget.email}", name);
  }

  Widget _card(Color color, List<Widget> children) => Material(
    color: color,
    elevation: 2,
    shadowColor: const Color(0x225B3DF5),
    borderRadius: BorderRadius.circular(22),
    clipBehavior: Clip.antiAlias,
    child: Column(children: children),
  );

  Widget _row(SaviniSettingsItem item, Color ink) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
    leading: Icon(item.icon, color: ink),
    title: Text(
      item.label,
      style: TextStyle(fontWeight: FontWeight.w600, color: ink),
    ),
    trailing: Icon(Icons.chevron_right, color: ink),
    onTap: item.onTap,
  );

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final background = dark ? const Color(0xFF14112B) : const Color(0xFFF7F5FF);
    final card = dark ? const Color(0xFF211D3D) : Colors.white;
    final ink = dark ? Colors.white : const Color(0xFF14112B);
    final title = _name.isEmpty ? context.tr("Ajouter votre nom", "Add your name", "أضف اسمك") : _name;
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: ink),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Text(
            context.tr("Paramètres", "Settings", "الإعدادات"),
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w700,
              color: ink,
            ),
          ),
          const SizedBox(height: 20),
          InkWell(
            onTap: _editName,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: _primary,
                  child: Text(
                    (_name.isEmpty ? widget.email : _name)[0].toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                      Text(
                        widget.email,
                        style: TextStyle(color: ink.withValues(alpha: 0.6)),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.edit_outlined, color: _primary),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _card(card, [for (final item in widget.main) _row(item, ink)]),
          const SizedBox(height: 16),
          _card(card, [for (final item in widget.more) _row(item, ink)]),
          const SizedBox(height: 24),
          SizedBox(
            height: 52,
            child: OutlinedButton(
              onPressed: widget.onLogout,
              style: OutlinedButton.styleFrom(
                backgroundColor: card,
                foregroundColor: const Color(0xFFFF6B58),
                side: const BorderSide(color: Color(0xFFFF6B58)),
                shape: const StadiumBorder(),
              ),
              child: Text(context.tr("Déconnexion", "Log out", "تسجيل الخروج")),
            ),
          ),
        ],
      ),
    );
  }
}
