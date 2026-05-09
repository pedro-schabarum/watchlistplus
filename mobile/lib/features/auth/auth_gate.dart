import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_state.dart';
import '../../screens/app_shell.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    if (app.restoring) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return app.authenticated ? const AppShell() : const LoginScreen();
  }
}
