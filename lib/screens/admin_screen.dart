import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../models.dart';
import '../state/app_state.dart';
import '../utils.dart';
import '../widgets/common.dart';
import 'register_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int _tab = 0;
  String _query = '';
  PayStatus? _filter;

  Future<void> _delete(AppUser u) async {
    final state = AppScope.of(context);
    if (await confirm(context, 'Hapus user?',
        'Data ${u.name} akan dihapus permanen.')) {
      await state.deleteUser(u);
    }
  }

  Future<void> _export() async {
    final state = AppScope.of(context);
    final box = context.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(ShareParams(
      files: [
        XFile.fromData(utf8.encode('\uFEFF${state.toCsv()}'), mimeType: 'text/csv')
      ],
      fileNameOverrides: ['laporan_smart_kost.csv'],
      // wajib untuk iPad
      sharePositionOrigin:
          box == null ? null : box.localToGlobal(Offset.zero) & box.size,
    ));
  }

  Widget _userCard(AppUser u) => Card(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(children: [
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(u.name),
              subtitle: Text(u.email),
              trailing: IconButton(
                  tooltip: 'Hapus user',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _delete(u)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(children: [
                StatusChip(u.status),
                const Spacer(),
                if (u.status != PayStatus.lunas)
                  TextButton(
                    onPressed: () => showDialog<void>(
                        context: context, builder: (_) => _ReviewDialog(u)),
                    child: Text(u.status == PayStatus.proses
                        ? 'Cek Bukti'
                        : 'ACC Manual'),
                  ),
              ]),
            ),
          ]),
        ),
      );

  List<Widget> _dashboard(AppState state) {
    final q = _query.toLowerCase();
    final list = state.residents
        .where((u) =>
            (_filter == null || u.status == _filter) &&
            (u.name.toLowerCase().contains(q) || u.email.contains(q)))
        .toList();
    return [
      TextFormField(
        initialValue: _query,
        onChanged: (v) => setState(() => _query = v),
        decoration: const InputDecoration(
            hintText: 'Cari Data Penghuni Kos', prefixIcon: Icon(Icons.search)),
      ),
      const SizedBox(height: 12),
      Wrap(spacing: 8, children: [
        for (final s in [null, ...PayStatus.values])
          ChoiceChip(
            label: Text(s?.label ?? 'Semua'),
            selected: _filter == s,
            onSelected: (_) => setState(() => _filter = s),
          ),
      ]),
      const SizedBox(height: 12),
      if (list.isEmpty) const Center(child: Text('Tidak ada data')),
      LayoutBuilder(builder: (context, c) {
        final width = c.maxWidth >= 700 ? (c.maxWidth - 12) / 2 : c.maxWidth;
        return Wrap(spacing: 12, children: [
          for (final u in list) SizedBox(width: width, child: _userCard(u)),
        ]);
      }),
      FilledButton.icon(
        onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => const RegisterScreen(byAdmin: true))),
        icon: const Icon(Icons.person_add_outlined),
        label: const Text('Tambah User'),
      ),
    ];
  }

  List<Widget> _report(AppState state) => [
        for (final s in PayStatus.values)
          Card(
            child: ListTile(
              leading: StatusChip(s),
              trailing: Text(
                  '${state.residents.where((u) => u.status == s).length} orang'),
            ),
          ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.payments_outlined),
            title: const Text('Total lunas'),
            trailing: Text(rupiah(state.amount *
                state.residents.where((u) => u.status == PayStatus.lunas).length)),
          ),
        ),
        BusyButton(
            label: 'Ekspor Laporan CSV',
            icon: Icons.download_outlined,
            onPressed: _export),
      ];

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final pages = <List<Widget>>[
      _dashboard(state),
      _report(state),
      [
        const _BillForm(),
        const SizedBox(height: 12),
        OutlinedButton.icon(
            onPressed: () => confirmLogout(context),
            icon: const Icon(Icons.logout),
            label: const Text('Keluar')),
      ],
    ];
    return Scaffold(
      appBar: AppBar(
          title: Text(['Dashboard Admin', 'Laporan', 'Pengaturan'][_tab])),
      body: PageBody(
          key: ValueKey(_tab),
          maxWidth: _tab == 0 ? 960 : 560,
          children: pages[_tab]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          NavigationDestination(
              icon: Icon(Icons.assessment_outlined), label: 'Laporan'),
          NavigationDestination(
              icon: Icon(Icons.settings_outlined), label: 'Pengaturan'),
        ],
      ),
    );
  }
}

class _ReviewDialog extends StatefulWidget {
  const _ReviewDialog(this.user);
  final AppUser user;

  @override
  State<_ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends State<_ReviewDialog> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  bool _done = false;

  Future<void> _review(bool approve) async {
    if (_done) return; // cegah Tolak dan Setujui ditekan bersamaan
    _done = true;
    await AppScope.of(context).review(widget.user, approve, _note.text);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.user;
    final waiting = u.status == PayStatus.proses;
    return AlertDialog(
      scrollable: true,
      title: Text(waiting ? 'Cek Bukti: ${u.name}' : 'ACC Manual: ${u.name}'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        if (waiting && u.proof != null)
          SizedBox(
            height: 260,
            width: 280,
            child: InteractiveViewer(
                child: Image.memory(base64Decode(u.proof!), fit: BoxFit.contain)),
          )
        else
          const Text('Tandai lunas, misalnya untuk pembayaran tunai.'),
        const SizedBox(height: 12),
        TextField(
            controller: _note,
            decoration: const InputDecoration(labelText: 'Catatan (opsional)')),
      ]),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        if (waiting)
          BusyButton(label: 'Tolak', onPressed: () => _review(false)),
        BusyButton(label: 'Setujui', onPressed: () => _review(true)),
      ],
    );
  }
}

class _BillForm extends StatefulWidget {
  const _BillForm();

  @override
  State<_BillForm> createState() => _BillFormState();
}

class _BillFormState extends State<_BillForm> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _info = TextEditingController();
  DateTime? _due;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_due != null) return;
    final state = AppScope.of(context);
    _amount.text = '${state.amount}';
    _info.text = state.info;
    _due = state.dueDate;
  }

  @override
  void dispose() {
    _amount.dispose();
    _info.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
        context: context,
        initialDate: _due,
        firstDate: DateTime(2020),
        lastDate: DateTime(2100));
    if (picked != null && mounted) setState(() => _due = picked);
  }

  Future<void> _save({bool newPeriod = false}) async {
    if (!_form.currentState!.validate()) return;
    final state = AppScope.of(context);
    if (newPeriod &&
        !await confirm(context, 'Mulai periode baru?',
            'Semua status menjadi Belum Bayar dan bukti lama dihapus. Ekspor CSV dulu bila perlu.')) {
      return;
    }
    await state.updateBill(int.parse(_amount.text), _due!, _info.text,
        newPeriod: newPeriod);
    if (mounted) showMessage(context, 'Pengaturan disimpan');
  }

  @override
  Widget build(BuildContext context) => Form(
        key: _form,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TextFormField(
            controller: _amount,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(9),
            ],
            validator: (v) =>
                (int.tryParse(v ?? '') ?? 0) > 0 ? null : 'Nominal harus > 0',
            decoration: const InputDecoration(
                labelText: 'Nominal tagihan', prefixText: 'Rp '),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.event_outlined),
              label: Text('Jatuh tempo: ${tanggal(_due!)}')),
          const SizedBox(height: 12),
          TextFormField(
              controller: _info,
              validator: wajib,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Informasi penghuni')),
          const SizedBox(height: 16),
          BusyButton(label: 'Simpan', onPressed: _save),
          const SizedBox(height: 8),
          BusyButton(
              label: 'Simpan & mulai periode baru',
              onPressed: () => _save(newPeriod: true)),
        ]),
      );
}
