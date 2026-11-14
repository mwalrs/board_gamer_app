import 'package:board_gamer_app/presentation/screens/event_overview.dart';
import 'package:board_gamer_app/themes/colors.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LoginWidget extends StatefulWidget {
  const LoginWidget({super.key});

  @override
  State<LoginWidget> createState() => _LoginWidgetState();
}

class _LoginWidgetState extends State<LoginWidget> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool successfulLogin = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return "Username darf nicht leer sein!";
    }
    if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(value)) {
      return "Verwendung einer ungültigen Email-Adresse";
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

  Future<void> _handleFirebaseAuthentication(
    String email,
    String password,
  ) async {
    

    try {

      await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: password);

      if (FirebaseAuth.instance.currentUser != null) {
        successfulLogin = true;
      }

      
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        debugPrint('No user found for that mail');
      }
      if (e.code == 'wrong-password') {
        debugPrint('Wrong password or mail');
      }
    } catch (e) {
      debugPrint(e.toString());
    }

    if (!mounted) {
      return;
    }

    if (successfulLogin) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const EventOverviewScreen()),
      );
    } else {
      _passwordController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Login fehlgeschlagen!',
            style: TextStyle(
              fontFamily: "Archivo",
              fontSize: 15,
              fontWeight: FontWeight.w400,
              height: 1.5,
              color: BoardGameColors.buttonLabel,
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            decoration: InputDecoration(
              hintText: "Username",
              labelText: "Username",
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
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  final email = _emailController.text;
                  final password = _passwordController.text;

                  _handleFirebaseAuthentication(email, password);
                }
              },
              icon: const Icon(Icons.arrow_forward),
              label: const Text("Anmelden"),
              iconAlignment: .end,
            ),
          ),
        ],
      ),
    );
  }
}
