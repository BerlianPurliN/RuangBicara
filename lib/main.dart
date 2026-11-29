import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:ruangbicara/pages/auth/auth_wrapper.dart';
import 'package:ruangbicara/pages/auth/login.dart';
import 'package:ruangbicara/routes/app_routes.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RuangBicara',
      onGenerateRoute: AppRoutes.onGenerateRoute,
      debugShowCheckedModeBanner: false,
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator(color: Colors.orange,)),
            );
          }

          if (snapshot.hasData) {
            return const AuthWrapper();
          }

          return const LoginPage();
        },
      ),
    );
  }
}