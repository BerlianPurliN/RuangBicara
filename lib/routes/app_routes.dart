import 'package:flutter/material.dart';
import 'package:ruangbicara/pages/ai/ai_triage.dart';
import 'package:ruangbicara/pages/ai/ai_triage_analysis.dart';
import 'package:ruangbicara/pages/auth/login.dart';
import 'package:ruangbicara/pages/auth/register.dart';
import 'package:ruangbicara/pages/auth/verify_email.dart';
import 'package:ruangbicara/pages/chat/chat-2.dart';
import 'package:ruangbicara/pages/faq/faq.dart';
import 'package:ruangbicara/screens/main_wrapper.dart';

class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String customerDashboard = '/customer-dashboard';
  static const String verifyEmail = '/verify-email';
  static const String chatRoom = '/chat-room';
  static const String aiTriage = '/ai';
  static const String aiTriageAnalysis = '/analysis';
  static const String jurnal = '/jurnal';
  static const String chat = '/chat';
  static const String faq = '/faq';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return _buildRoute(const LoginPage(), settings);
      case register:
        return _buildRoute(const RegisterPage(), settings);
      case verifyEmail:
        return _buildRoute(const VerifyEmailPage(), settings);
      case customerDashboard:
        return _buildRoute(const MainWrapper(), settings);
      case chat:
        return _buildRoute(const MainWrapper(initialIndex: 1), settings);
      case jurnal:
        return _buildRoute(const MainWrapper(initialIndex: 2), settings);
      case chatRoom:
        return _buildRoute(const ChatRoomPage(), settings);
      case aiTriage:
        return _buildRoute(const AiTriagePage(), settings);
      case aiTriageAnalysis:
        return _buildRoute(const AiTriageAnalysisPage(), settings);
      case faq:
        return _buildRoute(const FaqPage(), settings);
      default:
        return _buildRoute(
          Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: const Center(child: Text('Halaman tidak ditemukan (404)')),
          ),
          settings,
        );
    }
  }

  static Route<dynamic> _buildRoute(Widget page, RouteSettings settings) {
    return MaterialPageRoute(
      builder: (_) => page,
      settings: settings, // <-- MASUKKAN KOPERNYA KE SINI
    );
  }
}
