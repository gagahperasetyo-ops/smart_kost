enum PayStatus {
  belum('Belum Bayar'),
  proses('Proses'),
  lunas('Lunas');

  const PayStatus(this.label);
  final String label;
}

class AppUser {
  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.username,
    required this.passwordHash,
    this.isAdmin = false,
    this.status = PayStatus.belum,
    this.proof,
    this.note,
    List<String>? history,
  }) : history = history ?? [];

  final String id;
  final String name;
  final String email;
  final String username;
  final String passwordHash;
  final bool isAdmin;
  PayStatus status;
  String? proof; // foto bukti transfer (base64)
  String? note; // catatan admin
  final List<String> history;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'username': username,
        'passwordHash': passwordHash,
        'isAdmin': isAdmin,
        'status': status.name,
        'proof': proof,
        'note': note,
        'history': history,
      };

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: j['id'] as String,
        name: j['name'] as String,
        email: j['email'] as String,
        username: j['username'] as String,
        passwordHash: j['passwordHash'] as String,
        isAdmin: j['isAdmin'] as bool,
        status: PayStatus.values.byName(j['status'] as String),
        proof: j['proof'] as String?,
        note: j['note'] as String?,
        history: List<String>.from(j['history'] as List),
      );
}
