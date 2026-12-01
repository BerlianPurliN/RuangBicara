import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ruangbicara/pages/auth/auth_service.dart';
import 'package:ruangbicara/theme/colors.dart';
import 'package:url_launcher/url_launcher.dart';

class VerifyPhonePage extends StatefulWidget {
  const VerifyPhonePage({super.key});

  @override
  State<VerifyPhonePage> createState() => _VerifyPhonePageState();
}

class _VerifyPhonePageState extends State<VerifyPhonePage> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _authService = AuthService();

  bool _isSendingOtp = false;
  bool _isVerifyingOtp = false;
  bool _otpSent = false;
  String? _verificationId;
  int? _resendToken;
  int _resendCooldown = 0;
  Timer? _timer;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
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

  Future<void> _handleSendOtp({bool isResend = false}) async {
    final rawPhone = _phoneController.text.trim();
    if (rawPhone.isEmpty || rawPhone.length < 9) {
      _showSnackBar("Masukkan nomor telepon yang valid!", Colors.red);
      return;
    }

    setState(() => _isSendingOtp = true);

    await _authService.sendPhoneOtp(
      rawPhoneNumber: rawPhone,
      forceResendingToken: isResend ? _resendToken : null,
      onCodeSent: (verificationId, resendToken) {
        if (mounted) {
          setState(() {
            _verificationId = verificationId;
            _resendToken = resendToken;
            _otpSent = true;
            _isSendingOtp = false;
          });
          _startCooldown();
          _showSnackBar("Kode OTP telah dikirim via SMS.", Colors.green);
        }
      },
      onVerificationFailed: (errorMessage) {
        if (mounted) {
          setState(() => _isSendingOtp = false);
          _showSnackBar(errorMessage, Colors.red);
        }
      },
      onAutoVerified: (credential) async {
        try {
          await _authService.linkCredentialAndSavePhone(
            credential: credential,
            rawPhoneNumber: rawPhone,
          );
        } catch (e) {
          if (mounted) {
            _showSnackBar(
              e.toString().replaceFirst('Exception: ', ''),
              Colors.red,
            );
          }
        }
      },
    );
  }

  Future<void> _handleVerifyOtp() async {
    if (_verificationId == null) {
      _showSnackBar("Silakan minta kode OTP terlebih dahulu.", Colors.red);
      return;
    }
    if (_otpController.text.trim().length != 6) {
      _showSnackBar("Masukkan 6 digit kode OTP!", Colors.red);
      return;
    }

    setState(() => _isVerifyingOtp = true);
    try {
      await _authService.verifyAndLinkPhoneOtp(
        verificationId: _verificationId!,
        smsCode: _otpController.text.trim(),
        rawPhoneNumber: _phoneController.text.trim(),
      );
      // Firestore ter-update (phone & phoneVerified: true) -> AuthWrapper otomatis masuk CustomerDashboard
    } catch (e) {
      if (mounted) {
        _showSnackBar(e.toString().replaceFirst('Exception: ', ''), Colors.red);
      }
    } finally {
      if (mounted) setState(() => _isVerifyingOtp = false);
    }
  }

  Future<void> _handleContactAdminWa() async {
    final Uri waUrl = Uri.parse(
      "https://wa.me/6285730560388?text=${Uri.encodeComponent('Halo Admin, saya butuh kode OTP untuk tahap pengembangan.')}",
    );
    if (await canLaunchUrl(waUrl)) {
      await launchUrl(waUrl, mode: LaunchMode.externalApplication);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  InputDecoration _buildInputDecoration({
    required String label,
    required IconData icon,
    String? hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(color: AppColors.primary),
      prefixIcon: Icon(icon, color: AppColors.primary),
      filled: true,
      fillColor: Colors.white.withOpacity(0.3),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary),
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
              'assets/background.png',
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
          ),

          Positioned.fill(
            child: Container(color: Colors.white.withValues(alpha: 0.25)),
          ),

          // Layer 2: Konten Verifikasi Nomor Telepon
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
                          height: 110,
                          width: 110,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.phonelink_lock_rounded,
                            size: 54,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      const Text(
                        "Verifikasi Nomor Telepon",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Langkah 2 dari 2\nEmail Anda sudah terverifikasi. Masukkan nomor telepon aktif untuk menerima kode OTP.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Input Nomor Telepon
                      TextField(
                        controller: _phoneController,
                        enabled: !_otpSent,
                        keyboardType: TextInputType.phone,
                        style: const TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                        decoration: _buildInputDecoration(
                          label: "Nomor HP / WhatsApp",
                          hint: "08123456789",
                          icon: Icons.phone_android_outlined,
                        ),
                      ),
                      const SizedBox(height: 16),

                      if (!_otpSent) ...[
                        _isSendingOtp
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
                                onPressed: () => _handleSendOtp(),
                                child: const Text(
                                  "Kirim Kode OTP",
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                      ] else ...[
                        // Input 6 Digit OTP
                        TextField(
                          controller: _otpController,
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          style: const TextStyle(
                            color: Colors.black87,
                            letterSpacing: 6,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                          decoration: _buildInputDecoration(
                            label: "Kode OTP (6 Digit)",
                            icon: Icons.sms_outlined,
                          ),
                        ),

                        const Text(
                          "*Silahkan Hubungi Admin Untuk Mendapatkan Kode OTP\n(Karena Masih Dalam Tahap Pengembangan)",
                          style: TextStyle(fontSize: 13, color: Colors.grey),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            padding: const EdgeInsets.symmetric(
                              vertical: 16,
                              horizontal: 16,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _handleContactAdminWa,
                          icon: const Icon(Icons.chat),
                          label: const Text(
                            "Hubungi Admin WA (0857-3056-0388)",
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),

                        _isVerifyingOtp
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
                                onPressed: _handleVerifyOtp,
                                child: const Text(
                                  "Verifikasi & Lanjutkan",
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                        const SizedBox(height: 12),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _otpSent = false;
                                  _otpController.clear();
                                });
                              },
                              child: const Text(
                                "Ubah Nomor",
                                style: TextStyle(color: AppColors.primary),
                              ),
                            ),
                            TextButton(
                              onPressed: (_isSendingOtp || _resendCooldown > 0)
                                  ? null
                                  : () => _handleSendOtp(isResend: true),
                              child: Text(
                                _resendCooldown > 0
                                    ? "Kirim Ulang (${_resendCooldown}d)"
                                    : "Kirim Ulang OTP",
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],

                      const SizedBox(height: 24),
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
                          "Keluar / Lanjutkan Nanti",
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
