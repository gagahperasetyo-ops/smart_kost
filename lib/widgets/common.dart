import 'package:flutter/material.dart';

import '../models.dart';
import '../state/app_state.dart';
import '../theme.dart';

/// Konten berada di tengah dengan lebar maksimum (tablet/landscape).
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children, this.maxWidth = 560});
  final List<Widget> children;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: ListView(padding: const EdgeInsets.all(20), children: children),
          ),
        ),
      );
}

/// Tombol dengan loading state; mencegah tekan ganda.
class BusyButton extends StatefulWidget {
  const BusyButton(
      {super.key, required this.label, required this.onPressed, this.icon});
  final String label;
  final Future<void> Function() onPressed;
  final IconData? icon;

  @override
  State<BusyButton> createState() => _BusyButtonState();
}

class _BusyButtonState extends State<BusyButton> {
  bool _busy = false;

  Future<void> _run() async {
    setState(() => _busy = true);
    try {
      await widget.onPressed();
    } catch (e) {
      if (mounted) showMessage(context, 'Terjadi kesalahan: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => FilledButton(
        onPressed: _busy ? null : _run,
        child: _busy
            ? const SizedBox.square(
                dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
            : Row(mainAxisSize: MainAxisSize.min, children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, size: 20),
                  const SizedBox(width: 8),
                ],
                Flexible(child: Text(widget.label)),
              ]),
      );
}

class PasswordField extends StatefulWidget {
  const PasswordField(
      {super.key, required this.controller, required this.label, this.validator});
  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: widget.controller,
        obscureText: _hidden,
        validator: widget.validator ?? wajib,
        decoration: InputDecoration(
          labelText: widget.label,
          prefixIcon: const Icon(Icons.lock_outline),
          suffixIcon: IconButton(
            tooltip: _hidden ? 'Tampilkan password' : 'Sembunyikan password',
            icon: Icon(_hidden
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined),
            onPressed: () => setState(() => _hidden = !_hidden),
          ),
        ),
      );
}

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});
  final PayStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      PayStatus.lunas => const Color(0xFF15803D),
      PayStatus.proses => const Color(0xFFB45309),
      PayStatus.belum => const Color(0xFFB91C1C),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
          color: color.withValues(alpha: .1),
          borderRadius: BorderRadius.circular(20)),
      child: Text(status.label,
          style: TextStyle(color: color, fontWeight: FontWeight.w600)),
    );
  }
}

String? wajib(String? v) =>
    (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null;

String? emailValidator(String? v) =>
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v?.trim() ?? '')
        ? null
        : 'Format email tidak valid';

String? passwordValidator(String? v) =>
    (v?.length ?? 0) < 8 ? 'Minimal 8 karakter' : null;

void showMessage(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

Future<bool> confirm(BuildContext context, String title, String message) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true), child: const Text('Ya')),
        ],
      ),
    ) ??
    false;

Future<void> confirmLogout(BuildContext context) async {
  final state = AppScope.of(context);
  if (await confirm(context, 'Keluar', 'Keluar dari akun ini?')) {
    await state.logout();
  }
}

class Logo extends StatelessWidget {
  const Logo({super.key});

  @override
  Widget build(BuildContext context) => const CircleAvatar(
        radius: 40,
        backgroundColor: softBlue,
        child: Icon(Icons.home_rounded, size: 48, color: royal),
      );
}
