import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_state.dart';
import '../../widgets/app_error_banner.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _register = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('WatchList+', style: Theme.of(context).textTheme.displaySmall),
                    const SizedBox(height: 8),
                    Text(_register ? 'Crie sua conta para organizar tudo.' : 'Entre para continuar sua lista.'),
                    const SizedBox(height: 24),
                    AppErrorBanner(message: app.error),
                    if (_register) ...[
                      TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Nome'), validator: _required),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(controller: _email, decoration: const InputDecoration(labelText: 'E-mail'), validator: _required),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _password,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Senha'),
                      validator: (value) => (value == null || value.length < 8) ? 'Use pelo menos 8 caracteres.' : null,
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      onPressed: app.loading ? null : _submit,
                      icon: app.loading
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.login),
                      label: Text(_register ? 'Criar conta' : 'Entrar'),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _register = !_register),
                      child: Text(_register ? 'Ja tenho conta' : 'Criar uma conta'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _required(String? value) => value == null || value.trim().isEmpty ? 'Campo obrigatorio.' : null;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final app = context.read<AppState>();
    if (_register) {
      await app.register(_name.text, _email.text, _password.text);
    } else {
      await app.login(_email.text, _password.text);
    }
  }
}
