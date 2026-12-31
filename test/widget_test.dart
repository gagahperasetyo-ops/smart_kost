import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_kost/main.dart';
import 'package:smart_kost/models.dart';
import 'package:smart_kost/state/app_state.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('halaman login tampil', (tester) async {
    final state = AppState();
    await state.load();
    await tester.pumpWidget(SmartKostApp(state: state));
    expect(find.text('Smart Kost'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });

  test('alur bukti, persetujuan, dan penyimpanan', () async {
    final state = AppState();
    await state.load();
    final budi = state.residents.first;
    await state.submitProof(budi, 'abc');
    expect(budi.status, PayStatus.proses);
    await state.review(budi, true, '');
    final again = AppState();
    await again.load();
    expect(again.residents.first.status, PayStatus.lunas);
  });
}
