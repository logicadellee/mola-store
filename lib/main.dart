import 'package:flutter/material.dart';

import 'screens/login_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MolaStoreApp());
}

class MolaStoreApp extends StatelessWidget {
  const MolaStoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mola Store',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF7952D6),
        fontFamily: 'Roboto',
      ),
      home: const LoginScreen(),
    );
  }
}
