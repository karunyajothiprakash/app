import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'login_page.dart';

class VerificationPendingPage extends StatelessWidget {
  const VerificationPendingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            children: [

              const SizedBox(height: 60),

              // Logo
              Image.asset("assets/logo.png", height: 90),

              const SizedBox(height: 20),

              const Text(
                "Verification Pending",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B5E20),
                ),
              ),

              const SizedBox(height: 10),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  "Your account is under verification. You will receive login credentials once approved.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF546E7A),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Illustration
              Image.asset(
  "assets/verification.png",
  height: 360,   // Increased size
  fit: BoxFit.contain,
),


              const SizedBox(height: 40),

              const Text(
                "Please wait for approval...",
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF546E7A),
                ),
              ),

              const SizedBox(height: 15),

              // Progress Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 60),
                child: LinearProgressIndicator(
                  minHeight: 8,
                  backgroundColor: Colors.grey.shade300,
                  valueColor: const AlwaysStoppedAnimation(Color(0xFF2E7D32)),
                ),
              ),

              const SizedBox(height: 40),

              // Back to Login Button
              SizedBox(
                width: 200,
                height: 45,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    context.go('/login');
                  },
                  child: const Text(
                    "Back to Login",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
