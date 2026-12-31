import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _user = TextEditingController();
  final _pass = TextEditingController();

  @override
  void dispose() {
    _user.dispose();
    _pass.dispose();
    super.dispose();
  }

  void _register() => Navigator.push(
      context, MaterialPageRoute(builder: (_) => const RegisterScreen()));

  Future<void> _login() async {
    if (!_form.currentState!.validate()) return;
    final error = await AppScope.of(context).login(_user.text, _pass.text);
    if (error != null && mounted) showMessage(context, error);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(children: [
        const Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 200,
          child: CustomPaint(painter: _KostPainter()),
        ),
        PageBody(maxWidth: 420, children: [
          const SizedBox(height: 24),
          const Logo(),
          const SizedBox(height: 12),
          const Text('Smart Kost',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 30, fontWeight: FontWeight.bold, color: royalDark)),
          const Text('Bayar kos jadi mudah dan tertata',
              textAlign: TextAlign.center, style: TextStyle(color: ink)),
          const SizedBox(height: 24),
          SegmentedButton<int>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 0, label: Text('Login')),
              ButtonSegment(value: 1, label: Text('Register')),
            ],
            selected: const {0},
            onSelectionChanged: (_) => _register(),
          ),
          const SizedBox(height: 20),
          Form(
            key: _form,
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _user,
                    validator: wajib,
                    decoration: const InputDecoration(
                        labelText: 'Username/Email',
                        prefixIcon: Icon(Icons.person_outline)),
                  ),
                  const SizedBox(height: 12),
                  PasswordField(controller: _pass, label: 'Password'),
                  const SizedBox(height: 20),
                  BusyButton(label: 'Masuk', onPressed: _login),
                  TextButton(
                      onPressed: _register,
                      child: const Text('Belum punya akun? Daftar')),
                ]),
          ),
          const SizedBox(height: 160),
        ]),
      ]),
    );
  }
}

/// Ilustrasi lembut deretan bangunan kos.
class _KostPainter extends CustomPainter {
  const _KostPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final wall = Paint()..color = softBlue;
    final window = Paint()..color = const Color(0xFFCFE2FC);
    final w = size.width / 5;
    const heights = [0.55, 0.85, 0.65, 0.95, 0.5];
    for (var i = 0; i < 5; i++) {
      final top = size.height * (1 - heights[i]);
      canvas.drawRect(Rect.fromLTRB(i * w + 4, top, (i + 1) * w - 4, size.height), wall);
      for (var y = top + 14; y < size.height - 16; y += 30) {
        for (final x in [0.2, 0.58]) {
          canvas.drawRect(Rect.fromLTWH(i * w + w * x, y, w * .22, 14), window);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
