import 'package:flutter/material.dart';

import 'screens/admin_screen.dart';
import 'screens/login_screen.dart';
import 'screens/resident_screen.dart';
import 'state/app_state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  await state.load();
  runApp(SmartKostApp(state: state));
}

class SmartKostApp extends StatelessWidget {
  const SmartKostApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(
        title: 'Smart Kost',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: Builder(builder: (context) {
          final user = AppScope.of(context).currentUser;
          if (user == null) return const LoginScreen();
          return user.isAdmin ? const AdminScreen() : const ResidentScreen();
        }),
      ),
    );
  }
}
