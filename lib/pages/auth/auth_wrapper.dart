import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ruangbicara/pages/auth/login.dart';
import 'package:ruangbicara/pages/auth/verify_email.dart';
import 'package:ruangbicara/pages/auth/verify_phone.dart';
import 'package:ruangbicara/screens/main_wrapper.dart';
import 'package:ruangbicara/theme/colors.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const LoginPage();
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Colors.white,
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            body: Center(child: Text("Terjadi kesalahan: ${snapshot.error}")),
          );
        }

        if (snapshot.hasData && snapshot.data!.exists) {
          final userData = snapshot.data!.data() as Map<String, dynamic>;
          final role = userData['role'];

          if (role == 'admin') {
            return const Scaffold(
              body: Center(child: Text("Halaman Utama Admin (WIP)")),
            );
          }

          if (role == 'customer') {
            final bool isEmailVerified = userData['emailVerified'] == true;
            final bool isPhoneVerified = userData['phoneVerified'] == true;

            // Fase 1: Wajib verifikasi email terlebih dahulu
            if (!isEmailVerified) {
              return const VerifyEmailPage();
            }

            // Fase 2: Setelah email terverifikasi, wajib verifikasi nomor telepon
            if (!isPhoneVerified) {
              return const VerifyPhonePage();
            }

            // Fase 3: Kedua verifikasi selesai -> masuk ke Dashboard
            return const MainWrapper();
          }

          return const Scaffold(
            body: Center(child: Text("Role pengguna tidak valid.")),
          );
        }

        return const Scaffold(
          body: Center(
            child: Text("Data pengguna tidak ditemukan di database."),
          ),
        );
      },
    );
  }
}
