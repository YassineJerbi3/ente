import 'package:photos/ui/savini/savini_l10n.dart';
import 'package:material_ui/material_ui.dart';

const _primary = Color(0xFF5B3DF5);
const _ink = Color(0xFF14112B);
final _noLine = OutlineInputBorder(
  borderRadius: BorderRadius.circular(16),
  borderSide: BorderSide.none,
);

class SaviniAuthView extends StatelessWidget {
  const SaviniAuthView({
    super.key,
    required this.isLogin,
    required this.controller,
    required this.onChanged,
    required this.onSubmit,
    required this.onSwitch,
    this.error,
    this.terms,
    this.passwordController,
    this.passwordError,
    this.onForgot,
  });

  final bool isLogin;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback? onSubmit;
  final VoidCallback onSwitch;
  final String? error;
  final Widget? terms;
  final TextEditingController? passwordController;
  final String? passwordError;
  final VoidCallback? onForgot;

  static String pendingPassword = "";

  Widget _tab(String label, bool selected) => Expanded(
    child: InkWell(
      onTap: selected ? null : onSwitch,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              width: selected ? 3 : 1,
              color: selected ? _primary : const Color(0xFFE6E2F8),
            ),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: selected ? _primary : _ink,
          ),
        ),
      ),
    ),
  );

  Widget _social(BuildContext context, Widget icon) => OutlinedButton(
    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.tr("Bientôt disponible", "Coming soon", "قريباً"))),
    ),
    style: OutlinedButton.styleFrom(
      backgroundColor: Colors.white,
      elevation: 3,
      shadowColor: const Color(0x555B3DF5),
      minimumSize: const Size(76, 52),
      side: const BorderSide(color: Color(0xFFE6E2F8)),
      shape: const StadiumBorder(),
    ),
    child: icon,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.center,
            colors: [Color(0xFFE4DEFF), Colors.white],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 56, 28, 24),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset("assets/savini_logo.png", height: 52),
                  const SizedBox(width: 12),
                  const Text(
                    "Savini",
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 36),
              Row(
                children: [
                  _tab(context.tr("Connexion", "Log in", "الدخول"), isLogin),
                  _tab(context.tr("Inscription", "Sign up", "التسجيل"), !isLogin),
                ],
              ),
              const SizedBox(height: 28),
              TextField(
                controller: controller,
                onChanged: onChanged,
                onSubmitted: (_) => onSubmit?.call(),
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                autocorrect: false,
                style: const TextStyle(color: _ink),
                decoration: InputDecoration(
                  hintText: context.tr("Email", "Email", "البريد الإلكتروني"),
                  errorText: error,
                  prefixIcon: const Icon(Icons.mail_outline),
                  filled: true,
                  fillColor: const Color(0xFFF7F5FF),
                  border: _noLine,
                  enabledBorder: _noLine,
                  focusedBorder: _noLine,
                ),
              ),
              if (passwordController != null) ...[
                const SizedBox(height: 14),
                _PasswordField(passwordController!, onSubmit, passwordError),
                if (onForgot != null)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: onForgot,
                      child: Text(
                        context.tr("Mot de passe oublié ?", "Forgot password?", "نسيت كلمة السر؟"),
                        style: TextStyle(color: _primary),
                      ),
                    ),
                  ),
              ],
              if (terms != null) ...[const SizedBox(height: 16), terms!],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: onSubmit,
                  style: FilledButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(54),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(isLogin ? context.tr("Se connecter", "Log in", "تسجيل الدخول") : context.tr("S'inscrire", "Sign up", "إنشاء حساب")),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(child: Divider(color: Color(0xFFE6E2F8))),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text(context.tr("ou", "or", "أو"), style: TextStyle(color: _ink)),
                  ),
                  Expanded(child: Divider(color: Color(0xFFE6E2F8))),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _social(
                    context,
                    const CustomPaint(size: Size(24, 24), painter: _GoogleG()),
                  ),
                  const SizedBox(width: 16),
                  _social(context, const Icon(Icons.apple, color: _ink, size: 28)),
                ],
              ),
              const SizedBox(height: 28),
              TextButton(
                onPressed: onSwitch,
                child: Text(
                  isLogin
                      ? context.tr("Pas de compte ? S'inscrire", "No account? Sign up", "ليس لديك حساب؟ سجّل")
                      : context.tr("Déjà un compte ? Se connecter", "Have an account? Log in", "لديك حساب؟ ادخل"),
                  style: const TextStyle(color: _primary),
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

class _PasswordField extends StatefulWidget {
  const _PasswordField(this.controller, this.onSubmit, this.error);

  final String? error;

  final TextEditingController controller;
  final VoidCallback? onSubmit;

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      obscureText: _hidden,
      autocorrect: false,
      enableSuggestions: false,
      autofillHints: const [AutofillHints.password],
      onSubmitted: (_) => widget.onSubmit?.call(),
      style: const TextStyle(color: _ink),
      decoration: InputDecoration(
        hintText: context.tr("Mot de passe", "Password", "كلمة السر"),
        errorText: widget.error,
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          icon: Icon(_hidden ? Icons.visibility_off : Icons.visibility),
          onPressed: () => setState(() => _hidden = !_hidden),
        ),
        filled: true,
        fillColor: const Color(0xFFF7F5FF),
        border: _noLine,
        enabledBorder: _noLine,
        focusedBorder: _noLine,
      ),
    );
  }
}

class _GoogleG extends CustomPainter {
  const _GoogleG();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(2.5);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5;
    void arc(int color, double start, double sweep) => canvas.drawArc(
      rect,
      start,
      sweep,
      false,
      paint..color = Color(color),
    );
    arc(0xFFEA4335, 3.5, 2.0);
    arc(0xFFFBBC05, 2.5, 1.0);
    arc(0xFF34A853, 0.8, 1.7);
    arc(0xFF4285F4, 0, 0.8);
    canvas.drawRect(
      Rect.fromLTWH(size.width / 2, size.height / 2 - 2.25, size.width / 2, 4.5),
      Paint()..color = const Color(0xFF4285F4),
    );
  }

  @override
  bool shouldRepaint(_GoogleG oldDelegate) => false;
}
