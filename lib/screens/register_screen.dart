import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../widgets/common.dart';

/// Dipakai penghuni untuk mendaftar, dan admin untuk menambah user.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, this.byAdmin = false});
  final bool byAdmin;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    for (final c in [_name, _email, _pass, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final error = await AppScope.of(context).addUser(
        _name.text, _email.text, _pass.text,
        signIn: !widget.byAdmin);
    if (!mounted) return;
    if (error != null) {
      showMessage(context, error);
      return;
    }
    if (widget.byAdmin) showMessage(context, 'Penghuni ditambahkan');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          leading: const BackButton(),
          title: Text(widget.byAdmin ? 'Tambah User' : 'Daftar Akun')),
      body: PageBody(maxWidth: 420, children: [
        Form(
          key: _form,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            TextFormField(
              controller: _name,
              validator: wajib,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                  labelText: 'Nama Lengkap', prefixIcon: Icon(Icons.badge_outlined)),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
              validator: emailValidator,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                  labelText: 'Email', prefixIcon: Icon(Icons.mail_outline)),
            ),
            const SizedBox(height: 12),
            PasswordField(
                controller: _pass, label: 'Password', validator: passwordValidator),
            const SizedBox(height: 12),
            PasswordField(
              controller: _confirm,
              label: 'Konfirmasi Password',
              validator: (v) => v != _pass.text || (v?.isEmpty ?? true)
                  ? 'Password tidak sama'
                  : null,
            ),
            const SizedBox(height: 20),
            BusyButton(label: 'Daftar', onPressed: _submit),
          ]),
        ),
      ]),
    );
  }
}
