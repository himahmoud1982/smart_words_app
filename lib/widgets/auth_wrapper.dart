// lib/widgets/auth_wrapper.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../screens/home_screen.dart';
import '../screens/auth/login_screen.dart';

// ═══════════════════════════════════════════════════════════════
// 🔐 AUTH WRAPPER - Routes based on authentication state
// ═══════════════════════════════════════════════════════════════

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Show loading indicator while checking auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // User is logged in -> Navigate to HomeScreen
        if (snapshot.hasData) {
          // Load user data when authenticated
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Provider.of<UserProvider>(context, listen: false).loadUser();
          });
          return const HomeScreen();
        }

        // User is not logged in -> Navigate to LoginScreen
        return const LoginScreen();
      },
    );
  }
}
