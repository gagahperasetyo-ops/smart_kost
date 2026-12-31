import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models.dart';
import '../utils.dart';

/// Seluruh data aplikasi, disimpan lokal di perangkat.
class AppState extends ChangeNotifier {
  static const _key = 'smart_kost_v1';

  late SharedPreferences _prefs;
  List<AppUser> users = [];
  int amount = 500000;
  DateTime dueDate = DateTime(2026, 12, 25);
  String info = 'Pembayaran diverifikasi admin setelah bukti dikirim.';
  String? _sessionId;

  AppUser? get currentUser =>
      users.where((u) => u.id == _sessionId).firstOrNull;
  List<AppUser> get residents => users.where((u) => !u.isAdmin).toList();

  static String _hash(String username, String password) =>
      sha256.convert(utf8.encode('$username:$password')).toString();

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs.getString(_key);
    if (raw == null) {
      _seed();
      await _save();
      return;
    }
    final j = jsonDecode(raw) as Map<String, dynamic>;
    users = (j['users'] as List)
        .map((e) => AppUser.fromJson(e as Map<String, dynamic>))
        .toList();
    amount = j['amount'] as int;
    dueDate = DateTime.parse(j['dueDate'] as String);
    info = j['info'] as String;
    _sessionId = j['session'] as String?;
  }

  /// Akun contoh untuk demo. Hapus sebelum dipakai sungguhan.
  void _seed() {
    AppUser make(String id, String name, String username, String password,
            {bool admin = false, PayStatus status = PayStatus.belum}) =>
        AppUser(
          id: id,
          name: name,
          email: '$username@smartkost.test',
          username: username,
          passwordHash: _hash(username, password),
          isAdmin: admin,
          status: status,
        );
    users = [
      make('a1', 'Admin Kos', 'admin', 'admin123', admin: true),
      make('u1', 'Budi Santoso', 'budi', 'penghuni123'),
      make('u2', 'Siti Aminah', 'siti', 'penghuni123', status: PayStatus.lunas),
    ];
  }

  Future<void> _save() => _prefs.setString(
      _key,
      jsonEncode({
        'users': users.map((u) => u.toJson()).toList(),
        'amount': amount,
        'dueDate': dueDate.toIso8601String(),
        'info': info,
        'session': _sessionId,
      }));

  Future<void> _commit() async {
    await _save();
    notifyListeners();
  }

  Future<void> _delay() => Future.delayed(const Duration(milliseconds: 400));

  AppUser? _find(String login) {
    final q = login.trim().toLowerCase();
    return users.where((u) => u.username == q || u.email == q).firstOrNull;
  }

  /// Mengembalikan pesan galat, atau null jika berhasil.
  Future<String?> login(String login, String password) async {
    await _delay();
    final u = _find(login);
    if (u == null || u.passwordHash != _hash(u.username, password)) {
      return 'Username/email atau password salah';
    }
    _sessionId = u.id;
    await _commit();
    return null;
  }

  Future<String?> addUser(String name, String email, String password,
      {bool signIn = false}) async {
    await _delay();
    final mail = email.trim().toLowerCase();
    if (_find(mail) != null) return 'Email sudah terdaftar';
    final base = mail.split('@').first;
    var username = base;
    for (var i = 2; _find(username) != null; i++) {
      username = '$base$i';
    }
    final user = AppUser(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim(),
      email: mail,
      username: username,
      passwordHash: _hash(username, password),
    );
    users.add(user);
    if (signIn) _sessionId = user.id;
    await _commit();
    return null;
  }

  Future<void> logout() async {
    _sessionId = null;
    await _commit();
  }

  Future<void> deleteUser(AppUser u) async {
    if (u.isAdmin) return;
    users.removeWhere((x) => x.id == u.id);
    await _commit();
  }

  void _log(AppUser u, String text) =>
      u.history.insert(0, '${tanggal(DateTime.now())} • $text');

  Future<void> submitProof(AppUser u, String base64Image) async {
    await _delay();
    u
      ..status = PayStatus.proses
      ..proof = base64Image
      ..note = null;
    _log(u, 'Bukti ${rupiah(amount)} dikirim, menunggu verifikasi');
    await _commit();
  }

  Future<void> review(AppUser u, bool approve, String note) async {
    await _delay();
    u
      ..status = approve ? PayStatus.lunas : PayStatus.belum
      ..note = note.trim().isEmpty ? null : note.trim();
    _log(u, approve ? 'Pembayaran disetujui' : 'Bukti ditolak');
    await _commit();
  }

  /// Mengubah tagihan. newPeriod mereset semua status ke Belum Bayar.
  Future<void> updateBill(int newAmount, DateTime due, String newInfo,
      {bool newPeriod = false}) async {
    await _delay();
    amount = newAmount;
    dueDate = due;
    info = newInfo.trim();
    if (newPeriod) {
      for (final u in residents) {
        u
          ..status = PayStatus.belum
          ..proof = null
          ..note = null;
        _log(u, 'Tagihan baru jatuh tempo ${tanggal(due)}');
      }
    }
    await _commit();
  }

  String toCsv() {
    final rows = [
      ['Nama', 'Email', 'Status', 'Nominal', 'Jatuh Tempo', 'Catatan'],
      for (final u in residents)
        [u.name, u.email, u.status.label, '$amount', tanggal(dueDate), u.note ?? ''],
    ];
    return rows.map((r) => r.map(csvCell).join(',')).join('\r\n');
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
