import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:js' as js;
import 'package:go_router/go_router.dart';

class OtpPage extends StatefulWidget {
  final String email;

  const OtpPage({super.key, required this.email});

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  String _generatedOtp = '';
  bool _isLoading = false;
  bool _otpSent = false;
  String? _errorMessage;

  // ── EmailJS credentials ──
  static const String _serviceId = 'service_mlw7by4';
  static const String _templateId = 'template_movvlbd';
  static const String _publicKey = 'syphQmA9lKbF9eNOX';

  @override
  void initState() {
    super.initState();
    _sendOtp();
  }

  // Generate 6-digit OTP
  String _generateOtp() {
    final otp = (100000 + (DateTime.now().millisecondsSinceEpoch % 900000))
        .toString();
    return otp;
  }

  // Send OTP via EmailJS
 
  Future<void> _sendOtp() async {
  setState(() {
    _isLoading = true;
    _errorMessage = null;
  });

  _generatedOtp = _generateOtp();

  try {
    final result = await js.context.callMethod('sendOtpEmail', [
      widget.email,
      _generatedOtp,
    ]);

    setState(() {
      _otpSent = true;
      _isLoading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("✅ OTP sent to ${widget.email}"),
        backgroundColor: const Color(0xFF2E7D32),
      ),
    );
  } catch (e) {
    setState(() {
      _isLoading = false;
      _errorMessage = "Failed to send OTP. Try again.";
    });
  }
}

  // Verify OTP
  void _verifyOtp() {
    final enteredOtp = _controllers.map((c) => c.text).join();

    if (enteredOtp.length < 6) {
      setState(() => _errorMessage = "Please enter 6-digit OTP.");
      return;
    }

    if (enteredOtp == _generatedOtp) {
      // ✅ OTP correct — go to dashboard
      context.go('/dashboard?userName=User');
    } else {
      setState(() => _errorMessage = "❌ Invalid OTP. Please try again.");
    }
  }

  @override
  void dispose() {
    for (var c in _controllers) c.dispose();
    for (var f in _focusNodes) f.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF2E7D32)),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              // ICON
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(40),
                ),
                child: const Icon(Icons.mark_email_read_outlined,
                    color: Color(0xFF2E7D32), size: 40),
              ),

              const SizedBox(height: 20),

              const Text(
                "Verify your email",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B5E20),
                ),
              ),

              const SizedBox(height: 8),

              Text(
                "OTP sent to\n${widget.email}",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 30),

              // OTP BOXES
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(6, (index) {
                  return Container(
                    width: 45,
                    height: 55,
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE0E0E0)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _controllers[index],
                      focusNode: _focusNodes[index],
                      textAlign: TextAlign.center,
                      maxLength: 1,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B5E20),
                      ),
                      decoration: const InputDecoration(
                        counterText: '',
                        border: InputBorder.none,
                      ),
                      onChanged: (value) {
                        if (value.isNotEmpty && index < 5) {
                          _focusNodes[index + 1].requestFocus();
                        } else if (value.isEmpty && index > 0) {
                          _focusNodes[index - 1].requestFocus();
                        }
                        if (index == 5 && value.isNotEmpty) {
                          _verifyOtp();
                        }
                      },
                    ),
                  );
                }),
              ),

              const SizedBox(height: 20),

              // ERROR MESSAGE
              if (_errorMessage != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline,
                          color: Colors.red, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(_errorMessage!,
                            style: const TextStyle(
                                color: Colors.red, fontSize: 13)),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 24),

              // VERIFY BUTTON
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _isLoading ? null : _verifyOtp,
                  child: _isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : const Text(
                          "Verify OTP",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 16),

              // RESEND OTP
              TextButton(
                onPressed: _isLoading ? null : _sendOtp,
                child: const Text(
                  "Resend OTP",
                  style: TextStyle(
                    color: Color(0xFF2E7D32),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}