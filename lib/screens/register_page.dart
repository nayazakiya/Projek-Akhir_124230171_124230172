import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _retypeController = TextEditingController();

  bool _isRegistering = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _retypeController.dispose();
    super.dispose();
  }

  Future<void> _doRegister() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();
    final retype = _retypeController.text.trim();

    if (username.isEmpty || password.isEmpty || retype.isEmpty) {
      _showSnackBar('Semua field wajib diisi');
      return;
    }

    if (password.length < 4) {
      _showSnackBar('Password minimal 4 karakter');
      return;
    }

    if (password != retype) {
      _showSnackBar('Password tidak sama');
      return;
    }

    setState(() {
      _isRegistering = true;
    });

    try {
      final userBox = Hive.box('users');

      if (userBox.containsKey(username)) {
        _showSnackBar('Username sudah dipakai');
        return;
      }

      // Sederhana: simpan username -> password
      await userBox.put(username, password);

      _showSnackBar('Register sukses, silakan login');
      if (!mounted) return;
      Navigator.pop(context);
    } finally {
      if (mounted) {
        setState(() {
          _isRegistering = false;
        });
      }
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accentRed = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Register'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              Icon(
                Icons.person_add_alt_1_rounded,
                size: 56,
                color: accentRed,
              ),
              const SizedBox(height: 12),
              const Text(
                'Buat Akun Baru',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),

              // USERNAME
              TextField(
                controller: _usernameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 16),

              // PASSWORD
              TextField(
                controller: _passwordController,
                obscureText: true,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
              ),
              const SizedBox(height: 16),

              // RE-TYPE PASSWORD
              TextField(
                controller: _retypeController,
                obscureText: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _doRegister(),
                decoration: const InputDecoration(
                  labelText: 'Ulangi Password',
                  prefixIcon: Icon(Icons.lock_reset_outlined),
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: _isRegistering ? null : _doRegister,
                  child: _isRegistering
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : const Text('Register'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
