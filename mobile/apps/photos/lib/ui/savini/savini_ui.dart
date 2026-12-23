import 'package:material_ui/material_ui.dart';

const saviniPrimary = Color(0xFF5B3DF5);

bool _dark(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

Color saviniBackground(BuildContext context) =>
    _dark(context) ? const Color(0xFF14112B) : const Color(0xFFF7F5FF);

Color saviniInk(BuildContext context) =>
    _dark(context) ? Colors.white : const Color(0xFF14112B);

Color saviniCardColor(BuildContext context) =>
    _dark(context) ? const Color(0xFF211D3D) : Colors.white;

AppBar saviniAppBar(BuildContext context) => AppBar(
  backgroundColor: saviniBackground(context),
  elevation: 0,
  scrolledUnderElevation: 0,
  iconTheme: IconThemeData(color: saviniInk(context)),
);

class SaviniTitle extends StatelessWidget {
  const SaviniTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontSize: 30,
      fontWeight: FontWeight.w700,
      color: saviniInk(context),
    ),
  );
}

class SaviniBadge extends StatelessWidget {
  const SaviniBadge(this.icon, {super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) => Center(
    child: CircleAvatar(
      radius: 44,
      backgroundColor: saviniPrimary.withValues(alpha: 0.12),
      child: Icon(icon, size: 40, color: saviniPrimary),
    ),
  );
}
