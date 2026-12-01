import 'package:attendance_app/screens/auth/login_screen.dart';
import 'package:attendance_app/screens/home/home_screen.dart';
import 'package:attendance_app/services/auth_services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Wrapper utama untuk menentukan layar yang ditampilkan berdasarkan status login pengguna.
class AuthWrapper extends StatelessWidget {
  final AuthServices? authServices;

  const AuthWrapper({super.key, this.authServices});

  @override
  Widget build(BuildContext context) {
    final services = authServices ?? AuthServices();

    return StreamBuilder<User?>(
      stream: services.authStateChanges,
      builder: (context, snapshot) {
        // Menunggu status autentikasi
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final user = snapshot.data;

        // User null: LoginScreen
        if (user == null) {
          return LoginScreen(authServices: services);
        }

        // User ada: HomeScreen
        return HomeScreen(authServices: services);
      },
    );
  }
}
