import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:ruangbicara/pages/auth/auth_service.dart';
import 'package:ruangbicara/theme/colors.dart';

class VerifyEmailPage extends StatefulWidget {
  const VerifyEmailPage({super.key});

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  final _authService = AuthService();
  bool _isChecking = false;
  bool _isResending = false;
  int _resendCooldown = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCooldown() {
    setState(() => _resendCooldown = 60);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCooldown <= 1) {
        timer.cancel();
        if (mounted) setState(() => _resendCooldown = 0);
      } else {
        if (mounted) setState(() => _resendCooldown--);
      }
    });
  }

  Future<void> _handleCheckVerification() async {
    setState(() => _isChecking = true);
    try {
      final isVerified = await _authService.checkAndSyncEmailVerification();
      if (!isVerified && mounted) {
        _showSnackBar(
          "Email belum terverifikasi. Silakan klik tautan pada kotak masuk atau folder spam Anda.",
          Colors.orange.shade800,
        );
      }
      // Jika isVerified == true, Firestore ter-update dan AuthWrapper otomatis pindah ke VerifyPhonePage
    } catch (e) {
      if (mounted) {
        _showSnackBar(e.toString().replaceFirst('Exception: ', ''), Colors.red);
      }
    } finally {
      if (mounted) setState(() => _isChecking = false);
    }
  }

  Future<void> _handleResendEmail() async {
    if (_resendCooldown > 0) return;

    setState(() => _isResending = true);
    try {
      await _authService.resendEmailVerification();
      _startCooldown();
      if (mounted) {
        _showSnackBar(
          "Tautan verifikasi baru telah dikirim ke email Anda.",
          Colors.green,
        );
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar(e.toString().replaceFirst('Exception: ', ''), Colors.red);
      }
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  @override
  @override
  Widget build(BuildContext context) {
    final userEmail = FirebaseAuth.instance.currentUser?.email ?? '-';

    return Scaffold(
      backgroundColor: Colors.white,
      // Mencegah gambar background ikut terpotong/bergeser saat keyboard muncul
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          // Layer 1: Background gambar fleksibel (full screen)
          Positioned.fill(
            child: Image.asset(
              'assets/background.png',
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
          ),

          Positioned.fill(
            child: Container(
              color: Colors.white.withValues(alpha: 0.25),
            ),
          ),

          // Layer 2: Konten Verifikasi Email
          SafeArea(
            child: Padding(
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
                          height: 110,
                          width: 110,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.mark_email_unread_outlined,
                            size: 54,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      const Text(
                        "Verifikasi Email Anda",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Langkah 1 dari 2\nKami telah mengirimkan tautan verifikasi ke:",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        userEmail,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Silakan buka email tersebut dan klik tautan verifikasi, lalu tekan tombol di bawah ini.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Tombol Cek Status Verifikasi
                      _isChecking
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primary,
                              ),
                            )
                          : ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: _handleCheckVerification,
                              child: const Text(
                                "Saya Sudah Verifikasi Email",
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                      const SizedBox(height: 14),

                      // Tombol Kirim Ulang Email
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: (_isResending || _resendCooldown > 0)
                            ? null
                            : _handleResendEmail,
                        child: Text(
                          _resendCooldown > 0
                              ? "Kirim Ulang dalam ${_resendCooldown}d"
                              : (_isResending
                                    ? "Mengirim..."
                                    : "Kirim Ulang Email Verifikasi"),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Opsi Logout jika ingin login ulang / ganti akun
                      TextButton.icon(
                        onPressed: () async {
                          await _authService.logout();
                        },
                        icon: const Icon(
                          Icons.logout,
                          size: 18,
                          color: Colors.grey,
                        ),
                        label: const Text(
                          "Keluar / Ganti Akun",
                          style: TextStyle(color: Colors.grey),
                        ),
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
