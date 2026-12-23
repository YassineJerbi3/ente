import 'package:ente_components/ente_components.dart';
import "package:ente_strings/ente_strings.dart";
import 'package:material_ui/material_ui.dart';
import 'package:photos/services/account/user_service.dart';
import 'package:photos/ui/savini/savini_ui.dart';
import 'package:photos/utils/email_util.dart';

Future<void> showChangeEmailBottomSheet(BuildContext context) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute(builder: (_) => const _ChangeEmailPage()),
  );
}

class _ChangeEmailPage extends StatefulWidget {
  const _ChangeEmailPage();

  @override
  State<_ChangeEmailPage> createState() => _ChangeEmailPageState();
}

class _ChangeEmailPageState extends State<_ChangeEmailPage> {
  final _emailController = TextEditingController();
  bool _hasEmail = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.strings;

    return Scaffold(
      backgroundColor: saviniBackground(context),
      appBar: saviniAppBar(context),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          SaviniTitle(l10n.changeEmail),
          const SizedBox(height: 24),
          const SaviniBadge(Icons.mail_outline),
          const SizedBox(height: 24),
          Text(
            l10n.enterYourNewEmailAddress,
            style: TextStyle(color: saviniInk(context)),
          ),
          const SizedBox(height: 12),
          TextInputComponent(
            controller: _emailController,
            hintText: l10n.email,
            autofocus: true,
            isClearable: true,
            autocorrect: false,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textCapitalization: TextCapitalization.none,
            onSubmit: (_) => _verify(),
            onChanged: (_) {
              final hasEmail = _emailController.text.trim().isNotEmpty;
              if (_hasEmail == hasEmail) {
                return;
              }
              setState(() {
                _hasEmail = hasEmail;
              });
            },
          ),
          const SizedBox(height: 24),
          ButtonComponent(
            label: l10n.verify,
            isDisabled: !_hasEmail,
            onTap: () => _verify(),
          ),
        ],
      ),
    );
  }

  Future<void> _verify() async {
    final l10n = context.strings;
    final email = _emailController.text.trim();

    if (!isValidEmail(email)) {
      await showErrorBottomSheetComponent<void>(
        context: context,
        title: l10n.invalidEmailAddress,
        message: l10n.enterValidEmail,
        illustration: Image.asset('assets/warning-grey.png'),
      );
      return;
    }

    await UserService.instance.sendOtt(context, email, isChangeEmail: true);
  }
}
