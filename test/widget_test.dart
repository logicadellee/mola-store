import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/screens/splash_screen.dart';
import 'package:flutter_application_1/screens/login_screen.dart';
import 'package:flutter_application_1/viewmodels/auth_viewmodel.dart';
import 'package:flutter_application_1/viewmodels/profile_viewmodel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Mola Store menampilkan splash dan halaman login', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthViewModel()),
          ChangeNotifierProvider(create: (_) => ProfileViewModel()),
        ],
        child: const MolaStoreApp(),
      ),
    );

    // Memastikan SplashScreen berhasil ditampilkan.
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('MOLA STORE'), findsOneWidget);
    expect(find.text('Memeriksa sesi...'), findsOneWidget);

    // Menunggu proses pemeriksaan sesi.
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    // Pengguna tanpa token diarahkan ke halaman login.
    expect(find.byType(LoginScreen), findsOneWidget);

    // Memastikan tidak ada exception.
    expect(tester.takeException(), isNull);
  });
}
