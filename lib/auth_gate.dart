
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'services/auth_service.dart';
import 'screens/admin/login_screen.dart';
import 'screens/admin/admin_dashboard.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final AuthService _authService = AuthService();

  Future<void> logout() async {
    await _authService.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authService.authStateChanges,
      builder: (context, authSnapshot) {

        // Loading authentication state
        if (authSnapshot.connectionState ==
            ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // Authentication error
        if (authSnapshot.hasError) {
          return const _AccessMessageScreen(
            message: 'Unable to check login status.',
          );
        }

        final user = authSnapshot.data;

        // User is not logged in
        if (user == null) {
          return const LoginScreen();
        }

        // Check admin permission
        return FutureBuilder<bool>(
          key: ValueKey(user.uid),
          future: _authService.isAdmin(user),
          builder: (context, adminSnapshot) {

            if (adminSnapshot.connectionState ==
                ConnectionState.waiting) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (adminSnapshot.hasError) {
              return _AccessMessageScreen(
                message:
                    'Could not verify Admin access.\n'
                    '${adminSnapshot.error}',
                onLogout: logout,
              );
            }

            // Only approved admins can open dashboard
            if (adminSnapshot.data == true) {
              return const AdminDashboard();
            }

            return _AccessMessageScreen(
              message:
                  'Access Denied!\n'
                  'This account is not authorized as an Admin.',
              onLogout: logout,
            );
          },
        );
      },
    );
  }
}

class _AccessMessageScreen extends StatelessWidget {
  final String message;
  final VoidCallback? onLogout;

  const _AccessMessageScreen({
    required this.message,
    this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5FC),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(25),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.admin_panel_settings,
                    size: 65,
                    color: Color(0xFF6750A4),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Admin Verification',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  if (onLogout != null)
                    ElevatedButton.icon(
                      onPressed: onLogout,
                      icon: const Icon(Icons.logout),
                      label: const Text('Sign Out'),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
