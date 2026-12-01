import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:ruangbicara/pages/auth/auth_service.dart';
import 'package:ruangbicara/theme/colors.dart';
import 'package:ruangbicara/theme/fonts.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final _authService = AuthService();

  bool _isLoading = false;
  bool _isObscured = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (_usernameController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty ||
        _passwordController.text.trim().isEmpty) {
      _showSnackBar("Semua kolom harus diisi!", Colors.red.shade600);
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _authService.registerUser(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        username: _usernameController.text.trim(),
      );

      if (mounted) {
        _showSnackBar(
          "Registrasi berhasil! Silakan verifikasi email Anda.",
          Colors.green,
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar(
          e.toString().replaceFirst('Exception: ', ''),
          Colors.red.shade600,
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: AppFonts.body(color: Colors.white)),
        backgroundColor: color,
      ),
    );
  }

  InputDecoration _buildInputDecoration({
    required String label,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: AppFonts.body(color: AppColors.neutral),
      floatingLabelStyle: AppFonts.body(
        color: AppColors.primary,
        fontWeight: FontWeight.w600,
      ),
      prefixIcon: Icon(icon, color: AppColors.primary),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.secondary.withValues(alpha: 0.18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.neutral.withValues(alpha: 0.4)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
    );
  }

  @override
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      // Mencegah gambar background ikut terpotong/bergeser saat keyboard muncul
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          // Layer 1: Background gambar fleksibel (full screen)
          Positioned.fill(
            child: Image.asset(
              'assets/background.png', // Sesuaikan jika pakai file gambar khusus register
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
          ),

          Positioned.fill(
            child: Container(color: Colors.white.withValues(alpha: 0.25)),
          ),

          // Layer 2: Konten Form Registrasi
          SafeArea(
            child: Padding(
              // Memberi ruang scroll otomatis saat keyboard muncul
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                            child: Container(
                              height: 100,
                              width: 100,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.12,
                                    ),
                                    blurRadius: 20,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: Image.asset(
                                  'assets/logo_RuangBicara_only.png',
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          )
                          .animate()
                          .fadeIn(duration: 800.ms)
                          .scale(
                            begin: const Offset(0.5, 0.5),
                            curve: Curves.bounceOut,
                          )
                          .animate(onPlay: (controller) => controller.repeat())
                          .shimmer(
                            delay: 0.5.seconds,
                            duration: 1.seconds,
                            color: AppColors.secondary.withValues(alpha: 0.45),
                          ),
                      const SizedBox(height: 40),
                      Text(
                        "Silahkan Registrasi Akun Anda \nTerlebih Dahulu",
                        textAlign: TextAlign.center,
                        style: AppFonts.headingLarge(color: AppColors.primary),
                      ),
                      const SizedBox(height: 30),

                      // Input Username
                      TextField(
                        controller: _usernameController,
                        textInputAction: TextInputAction.next,
                        style: AppFonts.body(
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                        decoration: _buildInputDecoration(
                          label: "Username",
                          icon: Icons.person_outline,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Input Email
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        style: AppFonts.body(
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                        decoration: _buildInputDecoration(
                          label: "Email",
                          icon: Icons.email_outlined,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Input Password
                      TextField(
                        controller: _passwordController,
                        obscureText: _isObscured,
                        textInputAction: TextInputAction.done,
                        style: AppFonts.body(
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                        decoration: _buildInputDecoration(
                          label: "Password",
                          icon: Icons.lock_outline,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _isObscured
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: AppColors.neutral,
                            ),
                            onPressed: () {
                              setState(() {
                                _isObscured = !_isObscured;
                              });
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),

                      // Tombol Daftar
                      _isLoading
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primary,
                              ),
                            )
                          : Center(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 36,
                                    vertical: 12,
                                  ),
                                  minimumSize: const Size(120, 44),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 3,
                                  shadowColor: AppColors.primary.withValues(
                                    alpha: 0.4,
                                  ),
                                ),
                                onPressed: _handleRegister,
                                child: Text(
                                  "Daftar Sekarang",
                                  style: AppFonts.title(color: Colors.white),
                                ),
                              ),
                            ),

                      const SizedBox(height: 24),

                      // Navigasi Kembali ke Login
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Sudah punya akun? ",
                            style: AppFonts.body(color: AppColors.neutral),
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Text(
                              "Masuk di sini",
                              style: AppFonts.body(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
