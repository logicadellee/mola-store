import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/auth_viewmodel.dart';
import 'login_screen.dart';
import 'products_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const purple = Color(0xFF7952D6);

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) checkLogin();
    });
  }

  Future<void> checkLogin() async {
    final auth = context.read<AuthViewModel>();

    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    final isLoggedIn = await auth.checkSession();

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            isLoggedIn ? const ProductsScreen() : const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: purple,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.shopping_bag_rounded, size: 100, color: Colors.white),
              SizedBox(height: 24),
              Text(
                'MOLA STORE',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Belanja mudah dan terpercaya',
                style: TextStyle(fontSize: 14, color: Colors.white70),
              ),
              SizedBox(height: 45),
              CircularProgressIndicator(color: Colors.white),
              SizedBox(height: 16),
              Text('Memeriksa sesi...', style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }
}
