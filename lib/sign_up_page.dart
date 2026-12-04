import 'package:flutter/material.dart';

import 'login_page.dart';

class SignUpPage extends StatelessWidget {
  const SignUpPage({super.key});

  static const routeName = signUpRouteName;

  @override
  Widget build(BuildContext context) {
    return LoginScreen(
      initialSignUp: true,
      onAccountCreated: () {
        final navigator = Navigator.of(context);
        if (navigator.canPop()) navigator.pop();
      },
    );
  }
}
