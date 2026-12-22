import 'dart:async';

import 'package:email_validator/email_validator.dart';
import "package:ente_base/models/accounts.dart";
import "package:ente_components/ente_components.dart";
import "package:ente_strings/ente_strings.dart";
import "package:flutter/foundation.dart";
import "package:logging/logging.dart";
import 'package:material_ui/material_ui.dart';
import 'package:photos/core/configuration.dart';
import "package:photos/service_locator.dart";
import 'package:photos/services/account/user_service.dart';
import "package:photos/ui/savini/savini_auth_view.dart";
import "package:photos/ui/account/email_entry_page.dart";
import "package:photos/ui/account/login_pwd_verification_page.dart";
import "package:photos/ui/account/onboarding_page_scaffold.dart";

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _emailIsValid = false;
  bool _isSubmitting = false;
  String? _passwordError;
  bool _showValidationMessage = false;
  String? _email;
  Timer? _validationTimer;
  final _config = Configuration.instance;
  final Logger _logger = Logger('_LoginPageState');

  @override
  void initState() {
    super.initState();
    if ((_config.getEmail() ?? '').isNotEmpty) {
      _updateEmail(_config.getEmail()!);
    } else if (kDebugMode) {
      _updateEmail(const String.fromEnvironment("email"));
    }
  }

  void _updateEmail(String value) {
    if (value.isEmpty) return;
    _email = value.trim();
    _emailController.text = _email!;
    _emailIsValid = EmailValidator.validate(_email!);
  }

  @override
  void dispose() {
    _validationTimer?.cancel();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SaviniAuthView(
      isLogin: true,
      controller: _emailController,
      passwordController: _passwordController,
      passwordError: _passwordError,
      onForgot: () async {
        final email = _emailController.text.trim();
        if (!EmailValidator.validate(email)) return;
        await UserService.instance.setEmail(email);
        if (!context.mounted) return;
        await UserService.instance.sendOtt(
          context,
          email,
          isResetPasswordScreen: true,
          isForgotPassword: true,
        );
      },
      onChanged: _onEmailChanged,
      onSubmit: _emailIsValid ? _submitLoginEmail : null,
      error: _showValidationMessage && !_emailIsValid
          ? context.strings.invalidEmailAddress
          : null,
      onSwitch: () => Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const EmailEntryPage()),
      ),
    );
  }

  Widget _getBody() {
    return AutofillGroup(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextInputComponent(
            key: const ValueKey("emailInputField"),
            label: context.strings.email,
            hintText: context.strings.emailHint,
            controller: _emailController,
            groupId: _emailController,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            autocorrect: false,
            autofocus: true,
            isRequired: true,
            onSubmit: (_) => _submitLoginEmail(),
            onChanged: _onEmailChanged,
            message: _showValidationMessage
                ? _emailIsValid
                      ? context.strings.validEmailAddress
                      : context.strings.invalidEmailAddress
                : null,
            messageType: !_showValidationMessage
                ? TextInputComponentMessageType.helper
                : _emailIsValid
                ? TextInputComponentMessageType.success
                : TextInputComponentMessageType.alert,
          ),
        ],
      ),
    );
  }

  void _onEmailChanged(String value) {
    final trimmed = value.trim();
    if (trimmed == _email) return;
    _validationTimer?.cancel();

    final isValid = EmailValidator.validate(trimmed);

    setState(() {
      _email = trimmed;
      _emailIsValid = isValid;
      _showValidationMessage = false;
    });

    if (trimmed.isNotEmpty) {
      _validationTimer = Timer(const Duration(milliseconds: 1500), () {
        if (mounted) {
          setState(() {
            _showValidationMessage = true;
          });
        }
      });
    }
  }

  Future<void> _submitLoginEmail() async {
    if (_isSubmitting) return;
    final trimmed = _emailController.text.trim();
    final isValid = EmailValidator.validate(trimmed);
    if (!isValid) {
      setState(() {
        _email = trimmed;
        _emailIsValid = false;
        _showValidationMessage = true;
      });
      return;
    }
    _email = trimmed;
    if (_passwordController.text.isEmpty) {
      setState(() => _passwordError = "Entrez votre mot de passe");
      return;
    }
    setState(() => _passwordError = null);
    _isSubmitting = true;
    try {
      await _onLoginPressed(trimmed);
    } finally {
      _isSubmitting = false;
    }
  }

  Future<void> _onLoginPressed(String email) async {
    await UserService.instance.setEmail(email);
    PasswordLogin? login;
    try {
      login = await UserService.instance.prepareLogin(email);
    } catch (e) {
      _logger.severe('Error preparing login', e);
    }
    if (login != null) {
      if (!mounted) return;
      final wrong = await Navigator.of(context).push<bool>(
        PageRouteBuilder<bool>(
          opaque: false,
          pageBuilder: (_, _, _) => LoginPasswordVerificationPage(
            login: login!,
            initialPassword: _passwordController.text,
          ),
        ),
      );
      if (mounted && wrong == true) {
        setState(() => _passwordError = "Mot de passe incorrect");
      }
    } else {
      if (!mounted) return;
      await UserService.instance.sendOtt(
        context,
        email,
        isCreateAccountScreen: false,
        purpose: "login",
      );
    }
  }
}
