import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'login_page.dart';
import 'buyers_dashboard.dart';

// [MODIFIED] Using go_router
import 'package:go_router/go_router.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    // 1. Check if token exists in SharedPreferences
    final token = await ApiService.getToken();
    if (token == null || token.isEmpty) {
      // No token, redirect to Login
      if (mounted) {
        context.go('/login');
      }
      return;
    }

    // 2. Token exists, verify it with the profile endpoint
    final profileResponse = await ApiService.getProfile();

    if (profileResponse['success'] == true) {
      // Valid token, extract user name and go to Dashboard
      final dynamic data = profileResponse['data'];
      String userName = 'Buyer';
      
      if (data != null) {
        if (data['user'] != null && data['user']['name'] != null) {
          userName = data['user']['name'];
        } else if (data['name'] != null) {
          userName = data['name'];
        }
      }

      if (mounted) {
        context.go('/dashboard?userName=$userName');
      }
    } else {
      // Token is expired or invalid, clear it and redirect to Login
      await ApiService.logout();
      if (mounted) {
        context.go('/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Branding Logo
            Image.asset('assets/logo.png', height: 100),
            const SizedBox(height: 30),
            // Loading Indicator while API checks auth
            const CircularProgressIndicator(color: Color(0xFF2E7D32)),
            const SizedBox(height: 20),
            const Text(
              "Authenticating...",
              style: TextStyle(
                color: Color(0xFF1B5E20),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
