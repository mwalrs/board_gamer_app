import 'package:board_gamer_app/domain/exceptions/auth_exception.dart';
import 'package:board_gamer_app/domain/repositories/auth_repository.dart';
import 'package:board_gamer_app/themes/colors.dart';
import 'package:flutter/material.dart';

/// Login form. Navigation after a successful login is handled by
/// the AuthWrapper, which listens to the auth state.
class LoginWidget extends StatefulWidget {
  final AuthRepository repository;

  const LoginWidget({super.key, required this.repository});

  @override
  State<LoginWidget> createState() => _LoginWidgetState();
}

class _LoginWidgetState extends State<LoginWidget> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return 'Email darf nicht leer sein!';
    }
    if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(email)) {
      return 'Verwendung einer ungültigen Email-Adresse';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password darf nicht leer sein!';
    }
    if (value.length < 8) {
      return 'Password muss mindestens 8 Zeichen besitzen!';
    }
    return null;
  }

  Future<void> _handleFirebaseLogin() async {
    if (_isLoading || !_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      await widget.repository.login(
        _emailController.text.trim(),
        _passwordController.text,
      );
    } on AuthException catch (e) {
      if (!mounted) {
        return;
      }
      _passwordController.clear();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Failed Login')));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          children: [
            TextFormField(
              decoration: InputDecoration(
                hintText: 'E-Mail',
                labelText: 'E-Mail',
                prefixIcon: Icon(Icons.mail),
              ),
              controller: _emailController,
              validator: validateEmail,
            ),
            const SizedBox(height: 10),
            TextFormField(
              decoration: InputDecoration(
                hintText: "Password",
                labelText: "Password",
                prefixIcon: Icon(Icons.key),
              ),
              obscureText: true,
              controller: _passwordController,
              validator: validatePassword,
              onFieldSubmitted: (_) => _handleFirebaseLogin(),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _handleFirebaseLogin,
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Anmelden'),
                iconAlignment: .end,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
