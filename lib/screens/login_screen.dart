import 'package:flutter/material.dart';
<<<<<<< HEAD
=======

>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
import '../services/auth_service.dart';
import 'register_screen.dart';
import 'products_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;
  bool isPasswordVisible = false;

  static const Color purple = Color(0xFF7952D6);

  Future<void> handleLogin() async {
    if (emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
<<<<<<< HEAD
        const SnackBar(
          content: Text('Email dan password wajib diisi'),
        ),
=======
        const SnackBar(content: Text('Email dan password wajib diisi')),
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final result = await AuthService.login(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Login berhasil'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pushReplacement(
        context,
<<<<<<< HEAD
        MaterialPageRoute(
          builder: (context) => const ProductsScreen(),
        ),
=======
        MaterialPageRoute(builder: (context) => const ProductsScreen()),
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
<<<<<<< HEAD
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
=======
          content: Text(e.toString().replaceFirst('Exception: ', '')),
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void openRegister() {
    Navigator.push(
      context,
<<<<<<< HEAD
      MaterialPageRoute(
        builder: (context) => const RegisterScreen(),
      ),
=======
      MaterialPageRoute(builder: (context) => const RegisterScreen()),
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FC),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    height: 85,
                    width: 85,
                    decoration: BoxDecoration(
                      color: purple,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: const Icon(
                      Icons.shopping_bag_rounded,
                      color: Colors.white,
                      size: 45,
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                const Center(
                  child: Text(
                    'MOLA STORE',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                const Center(
                  child: Text(
                    'Belanja mudah, nyaman, dan terpercaya',
<<<<<<< HEAD
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                    ),
=======
                    style: TextStyle(color: Colors.grey, fontSize: 13),
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
                  ),
                ),

                const SizedBox(height: 40),

                const Text(
                  'Selamat Datang!',
<<<<<<< HEAD
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
=======
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
                ),

                const SizedBox(height: 8),

                const Text(
                  'Silakan login untuk melanjutkan belanja.',
                  style: TextStyle(color: Colors.grey),
                ),

                const SizedBox(height: 25),

                const Text(
                  'Email',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),

                const SizedBox(height: 10),

                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    hintText: 'Masukkan email',
                    prefixIcon: const Icon(Icons.email_outlined),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Password',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),

                const SizedBox(height: 10),

                TextField(
                  controller: passwordController,
                  obscureText: !isPasswordVisible,
                  decoration: InputDecoration(
                    hintText: 'Masukkan password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        isPasswordVisible
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          isPasswordVisible = !isPasswordVisible;
                        });
                      },
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : handleLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: purple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: isLoading
<<<<<<< HEAD
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
=======
                        ? const CircularProgressIndicator(color: Colors.white)
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
                        : const Text(
                            'LOGIN',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 20),

                Center(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      const Text(
                        'Belum punya akun? ',
                        style: TextStyle(color: Colors.grey),
                      ),
                      GestureDetector(
                        onTap: openRegister,
                        child: const Text(
                          'Daftar sekarang!',
                          style: TextStyle(
                            color: purple,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
<<<<<<< HEAD
}
=======
}
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
