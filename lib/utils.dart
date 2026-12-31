const _months = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', //
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
];

String tanggal(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

String rupiah(int value) {
  final s = value.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.');
  return 'Rp $s';
}

/// Mengamankan sel CSV, termasuk dari rumus berbahaya di Excel/Sheets.
String csvCell(String v) {
  final safe = v.startsWith(RegExp(r'[=+\-@]')) ? "'$v" : v;
  return '"${safe.replaceAll('"', '""')}"';
}
