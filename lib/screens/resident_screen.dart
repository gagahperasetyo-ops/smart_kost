import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';

class ResidentScreen extends StatefulWidget {
  const ResidentScreen({super.key});

  @override
  State<ResidentScreen> createState() => _ResidentScreenState();
}

class _ResidentScreenState extends State<ResidentScreen> {
  int _tab = 0;

  Future<void> _sendProof(AppUser user) async {
    final state = AppScope.of(context);
    final file = await ImagePicker().pickImage(
        source: ImageSource.gallery, maxWidth: 900, imageQuality: 60);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    if (!await confirm(context, 'Kirim bukti?', 'Kirim foto ini ke admin?')) return;
    await state.submitProof(user, base64Encode(bytes));
    if (mounted) showMessage(context, 'Proses menunggu verifikasi admin');
  }

  Future<void> _qris(AppUser user, int amount) async {
    final paid = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Bayar dengan QRIS'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.qr_code_2, size: 160, color: ink),
          Text(rupiah(amount),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const Text('Contoh saja, bukan QRIS asli. Jangan transfer.',
              textAlign: TextAlign.center),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false), child: const Text('Tutup')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Unggah bukti')),
        ],
      ),
    );
    if (paid == true && mounted) await _sendProof(user);
  }

  List<Widget> _home(AppState state, AppUser user) {
    final today = DateUtils.dateOnly(DateTime.now());
    final late = user.status == PayStatus.belum && today.isAfter(state.dueDate);
    return [
      Text('Halo, ${user.name}',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Text('Tagihan Kos Anda'),
            Text(rupiah(state.amount),
                style: const TextStyle(
                    fontSize: 32, fontWeight: FontWeight.bold, color: royalDark)),
            Text('Jatuh tempo ${tanggal(state.dueDate)}'),
            if (late)
              const Text('Sudah melewati jatuh tempo',
                  style: TextStyle(color: Color(0xFFB91C1C))),
            const SizedBox(height: 8),
            Align(alignment: Alignment.centerLeft, child: StatusChip(user.status)),
            if (user.note != null) Text('Catatan admin: ${user.note}'),
            const SizedBox(height: 16),
            if (user.status == PayStatus.belum) ...[
              BusyButton(
                  label: 'Pakai QRIS',
                  icon: Icons.qr_code_2,
                  onPressed: () => _qris(user, state.amount)),
              const SizedBox(height: 8),
              BusyButton(
                  label: 'Kirim Bukti TF',
                  icon: Icons.upload_file_outlined,
                  onPressed: () => _sendProof(user)),
            ] else if (user.status == PayStatus.proses)
              const Text('Proses menunggu verifikasi admin')
            else
              const Text('Terima kasih, tagihan sudah lunas.'),
          ]),
        ),
      ),
      Card(
        color: softBlue,
        child: ListTile(
          leading: const Icon(Icons.info_outline, color: royal),
          title: const Text('Informasi'),
          subtitle: Text(state.info),
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.currentUser;
    if (user == null) return const SizedBox.shrink();

    final pages = <List<Widget>>[
      _home(state, user),
      [
        if (user.history.isEmpty)
          const Center(child: Text('Belum ada riwayat pembayaran')),
        for (final h in user.history)
          Card(
              child: ListTile(
                  leading: const Icon(Icons.receipt_long_outlined),
                  title: Text(h))),
      ],
      [
        const Logo(),
        const SizedBox(height: 16),
        Card(
          child: Column(children: [
            ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(user.name),
                subtitle: Text('Username: ${user.username}')),
            ListTile(
                leading: const Icon(Icons.mail_outline), title: Text(user.email)),
          ]),
        ),
        OutlinedButton.icon(
            onPressed: () => confirmLogout(context),
            icon: const Icon(Icons.logout),
            label: const Text('Keluar')),
      ],
    ];

    return Scaffold(
      appBar: AppBar(title: Text(['Smart Kost', 'Riwayat', 'Profil'][_tab])),
      body: PageBody(children: pages[_tab]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Beranda'),
          NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined), label: 'Riwayat'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }
}
