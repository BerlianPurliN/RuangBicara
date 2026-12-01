import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:ruangbicara/pages/auth/auth_service.dart';
import 'package:ruangbicara/routes/app_routes.dart';
import 'package:ruangbicara/theme/colors.dart';
import 'package:ruangbicara/theme/fonts.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();

  bool _isLoading = false;
  bool _isObscured = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showErrorSnackBar("Email dan password wajib diisi.");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final String? role = await _authService.loginUser(email, password);

      if (!mounted) return;

      if (role == 'customer') {
        Navigator.pushReplacementNamed(context, AppRoutes.customerDashboard);
      } else if (role == 'PM') {
        // TODO: Arahkan ke route khusus role PM jika sudah tersedia
        _showErrorSnackBar("Halaman untuk role PM belum tersedia.");
      } else {
        _showErrorSnackBar("Data role tidak ditemukan.");
      }
    } catch (e) {
      if (!mounted) return;
      _showErrorSnackBar("Login Gagal: ${e.toString()}");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: AppFonts.body(color: Colors.white)),
        backgroundColor: Colors.red.shade600,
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
              'assets/background.png', // Sesuaikan nama file gambar Anda
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
          ),

          Positioned.fill(
            child: Container(color: Colors.white.withValues(alpha: 0.25)),
          ),

          // Layer 2: Konten Form Login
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
                              padding: const EdgeInsets.all(10.0),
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
                        "Haloo, Selamat Datang",
                        textAlign: TextAlign.center,
                        style: AppFonts.headingLarge(color: AppColors.primary),
                      ),
                      const SizedBox(height: 30),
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
                      TextField(
                        controller: _passwordController,
                        obscureText: _isObscured,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _isLoading ? null : _handleLogin(),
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
                              setState(() => _isObscured = !_isObscured);
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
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
                                  // Padding horizontal mengatur ruang kiri-kanan teks, vertical diperkecil agar lebih ringkas
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 36,
                                    vertical: 12,
                                  ),
                                  // Mencegah tombol terlalu kecil jika teksnya pendek, tetap fleksibel jika teks panjang
                                  minimumSize: const Size(120, 44),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 3,
                                  shadowColor: AppColors.primary.withValues(
                                    alpha: 0.4,
                                  ),
                                ),
                                onPressed: _handleLogin,
                                child: Text(
                                  "Masuk",
                                  style: AppFonts.title(color: Colors.white),
                                ),
                              ),
                            ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Belum punya akun? ",
                            style: AppFonts.body(color: AppColors.neutral),
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.pushNamed(context, AppRoutes.register);
                            },
                            child: Text(
                              "Daftar sekarang",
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
