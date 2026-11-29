import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String?> loginUser(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();

      if (userDoc.exists) {
        return userDoc.get('role') as String?;
      } else {
        throw Exception("Data pengguna tidak ditemukan di Firestore.");
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        throw Exception("Email tidak terdaftar.");
      } else if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        throw Exception("Email atau password salah.");
      } else {
        throw Exception(e.message ?? "Terjadi kesalahan saat login.");
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  /// Tahap 1: Register awal hanya menyimpan username, role, dan status verifikasi (false).
  /// Field 'email' dan 'phone' TIDAK dimasukkan dulu ke Firestore sebelum terverifikasi.
  Future<void> registerUser({
    required String email,
    required String password,
    required String username,
  }) async {
    try {
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      final user = userCredential.user!;

      await _firestore.collection('users').doc(user.uid).set({
        'username': username,
        'role': 'customer',
        'emailVerified': false,
        'phoneVerified': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      await user.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        throw Exception("Password terlalu lemah (minimal 6 karakter).");
      } else if (e.code == 'email-already-in-use') {
        throw Exception("Email sudah terdaftar, gunakan email lain.");
      } else {
        throw Exception(e.message ?? "Terjadi kesalahan saat registrasi.");
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Tahap 2A: Kirim ulang email verifikasi
  Future<void> resendEmailVerification() async {
    final user = _auth.currentUser;
    if (user == null) throw Exception("Sesi pengguna tidak ditemukan.");
    await user.reload();
    if (!user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  /// Tahap 2B: Cek status emailVerified di Firebase Auth.
  /// Jika sudah true, baru simpan 'email' ke Firestore dan ubah emailVerified -> true.
  Future<bool> checkAndSyncEmailVerification() async {
    final user = _auth.currentUser;
    if (user == null) throw Exception("Sesi pengguna tidak ditemukan.");

    await user.reload();
    final refreshedUser = _auth.currentUser;

    if (refreshedUser != null && refreshedUser.emailVerified) {
      await _firestore.collection('users').doc(refreshedUser.uid).update({
        'email': refreshedUser.email,
        'emailVerified': true,
      });
      return true;
    }
    return false;
  }

  /// Helper format nomor HP ke standar E.164 (+62...)
  String formatPhoneNumber(String rawPhone) {
    String cleaned = rawPhone.trim().replaceAll(RegExp(r'[\s\-]'), '');
    if (cleaned.startsWith('0')) {
      return '+62${cleaned.substring(1)}';
    } else if (cleaned.startsWith('62')) {
      return '+$cleaned';
    } else if (!cleaned.startsWith('+')) {
      return '+62$cleaned';
    }
    return cleaned;
  }

  /// Tahap 3A: Mengirim kode OTP SMS ke nomor telepon user
  Future<void> sendPhoneOtp({
    required String rawPhoneNumber,
    required Function(String verificationId, int? resendToken) onCodeSent,
    required Function(String errorMessage) onVerificationFailed,
    required Function(PhoneAuthCredential credential) onAutoVerified,
    int? forceResendingToken,
  }) async {
    final formattedPhone = formatPhoneNumber(rawPhoneNumber);

    await _auth.verifyPhoneNumber(
      phoneNumber: formattedPhone,
      forceResendingToken: forceResendingToken,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (PhoneAuthCredential credential) async {
        onAutoVerified(credential);
      },
      verificationFailed: (FirebaseAuthException e) {
        if (e.code == 'invalid-phone-number') {
          onVerificationFailed("Format nomor telepon tidak valid.");
        } else if (e.code == 'too-many-requests') {
          onVerificationFailed("Terlalu banyak percobaan. Coba lagi nanti.");
        } else {
          onVerificationFailed(e.message ?? "Gagal mengirim kode OTP.");
        }
      },
      codeSent: (String verificationId, int? resendToken) {
        onCodeSent(verificationId, resendToken);
      },
      codeAutoRetrievalTimeout: (String verificationId) {},
    );
  }

  /// Tahap 3B: Menautkan kredensial OTP ke akun user saat ini (linkWithCredential)
  /// dan menyimpan 'phone' ke Firestore hanya setelah verifikasi sukses.
  Future<void> verifyAndLinkPhoneOtp({
    required String verificationId,
    required String smsCode,
    required String rawPhoneNumber,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception("Sesi pengguna tidak ditemukan.");

      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode.trim(),
      );

      await linkCredentialAndSavePhone(
        credential: credential,
        rawPhoneNumber: rawPhoneNumber,
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-verification-code') {
        throw Exception("Kode OTP salah. Silakan periksa kembali.");
      } else if (e.code == 'credential-already-in-use') {
        throw Exception("Nomor telepon ini sudah digunakan akun lain.");
      } else if (e.code == 'provider-already-linked') {
        // Jika sudah ter-link di Auth, tetap pastikan tersimpan di Firestore
        final formattedPhone = formatPhoneNumber(rawPhoneNumber);
        await _firestore.collection('users').doc(_auth.currentUser!.uid).update(
          {'phone': formattedPhone, 'phoneVerified': true},
        );
      } else {
        throw Exception(e.message ?? "Verifikasi nomor telepon gagal.");
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Dipakai baik oleh input OTP manual maupun auto-verification Android
  Future<void> linkCredentialAndSavePhone({
    required PhoneAuthCredential credential,
    required String rawPhoneNumber,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception("Sesi pengguna tidak ditemukan.");

    final formattedPhone = formatPhoneNumber(rawPhoneNumber);
    await user.linkWithCredential(credential);

    await _firestore.collection('users').doc(user.uid).update({
      'phone': formattedPhone,
      'phoneVerified': true,
    });
  }
}
