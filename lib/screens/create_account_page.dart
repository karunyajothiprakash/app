import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../country_data.dart';
import 'login_page.dart'; // <-- Make sure this file exists
import 'verification_pending_page.dart';
import '../services/api_service.dart';

class CreateAccountPage extends StatefulWidget {
  final String userType;
  const CreateAccountPage({super.key, required this.userType});

  @override
  State<CreateAccountPage> createState() => _CreateAccountPageState();
}

class _CreateAccountPageState extends State<CreateAccountPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController companyController = TextEditingController();
  final TextEditingController gstController = TextEditingController();
  final TextEditingController address1Controller = TextEditingController();
  final TextEditingController address2Controller = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;
  bool _obscurePassword = true;

  String? selectedLanguage;
  String? selectedState;
  CountryData? selectedCountry;
  CountryData? selectedPhoneCodeCountry;
  String? selectedProduct;
  String? selectedCapacity;

  final List<String> indianStates = [
    "Andhra Pradesh","Arunachal Pradesh","Assam","Bihar","Chhattisgarh",
    "Goa","Gujarat","Haryana","Himachal Pradesh","Jharkhand","Karnataka",
    "Kerala","Madhya Pradesh","Maharashtra","Odisha","Punjab","Rajasthan",
    "Tamil Nadu","Telangana","Uttar Pradesh","Uttarakhand","West Bengal",
    "Delhi","Jammu & Kashmir","Ladakh","Puducherry"
  ];

  final List<String> products = [
    "Vegetables","Fruits","Grains","Spices","Flowers","Others"
  ];

  final List<String> capacity = [
    "Below 1 Ton","1 - 5 Ton","5 - 10 Ton","10+ Ton"
  ];

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    companyController.dispose();
    gstController.dispose();
    address1Controller.dispose();
    address2Controller.dispose();
    super.dispose();
  }

  // Handle Registration
  Future<void> _handleRegister() async {
    final name = nameController.text.trim();
    final phone = phoneController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    
    // Basic validation
    if (name.isEmpty || phone.isEmpty || email.isEmpty || password.isEmpty) {
      setState(() => _errorMessage = "Please fill in Name, Phone, Email and Password");
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    // Map the userType string to role
    String role = 'buyer';
    if (widget.userType == 'Farmer') role = 'seller';

    final result = await ApiService.register(
      name: name,
      email: email,
      password: password,
      phone: phone,
      role: role,
    );

    setState(() => _isLoading = false);

    if (result['success']) {
      if (mounted) {
        context.go('/verification-pending');
      }
    } else {
      setState(() {
        _errorMessage = result['message'] ?? 'Registration failed. Try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isInternational = widget.userType == "International Buyer";
    bool isFarmer = widget.userType == "Farmer";

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1B5E20)),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/register');
            }
          },
        ),
      ),
      backgroundColor: const Color(0xFFF7F9FC),
      body: ScrollConfiguration(
        behavior: NoGlowScrollBehavior(),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 10),
              Image.asset("assets/logo.png", height: 80),
              const SizedBox(height: 10),
              const Text(
                "SHASTIKA GLOBAL IMPEX",
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1B5E20)),
              ),
              const Text(
                "PRIVATE LIMITED",
                style: TextStyle(fontSize: 14, color: Color(0xFF1B5E20)),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Step 2/2"),
                  const SizedBox(width: 10),
                  Container(
                    width: 120,
                    height: 6,
                    decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10)),
                    child: FractionallySizedBox(
                      widthFactor: 1,
                      child: Container(
                        decoration: BoxDecoration(
                            color: const Color(0xFF2E7D32),
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  )
                ],
              ),
              const SizedBox(height: 25),
              const Text("Create Account",
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B5E20))),
              Text("${widget.userType} - Step 2/2",
                  style: const TextStyle(
                      fontSize: 14, color: Color(0xFF546E7A))),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10)
                    ],
                  ),
                  child: Column(
                    children: [
                      // ===== ERROR MESSAGE ======
                      if (_errorMessage != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(color: Colors.red, fontSize: 13),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // ===== FULL NAME + COUNTRY =====
                      Row(
                        children: [
                          Expanded(
                            child: buildInput(icon: Icons.person_outline, hint: "Enter full name", controller: nameController),
                          ),
                          if (isInternational) ...[
                            const SizedBox(width: 10),
                            Expanded(child: buildCountryDropdown())
                          ]
                        ],
                      ),
                      const SizedBox(height: 12),

                      // ===== PHONE FIELD =====
                      if (isInternational)
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF2F4F7),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                selectedPhoneCodeCountry?.phoneCode ?? "+ Code",
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(child: buildInput(icon: Icons.phone, hint: "Enter phone number", controller: phoneController)),
                          ],
                        ),

                      if (!isInternational)
                        buildInput(icon: Icons.phone, hint: "Enter phone number", controller: phoneController),

                      const SizedBox(height: 12),

                      // ===== EMAIL OR FARM NAME =====
                      // Everyone needs an email for login!
                      buildInput(icon: Icons.email_outlined, hint: "Enter your email address", controller: emailController),
                      const SizedBox(height: 12),

                      // ===== PASSWORD =====
                      buildInput(
                        icon: Icons.lock_outline,
                        hint: "Create password",
                        controller: passwordController,
                        obscureText: _obscurePassword,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword ? Icons.visibility_off : Icons.visibility,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            setState(() => _obscurePassword = !_obscurePassword);
                          },
                        ),
                      ),
                      const SizedBox(height: 12),

                      // ===== COMPANY + GST (Buyers only) =====
                      if (!isFarmer) ...[
                        buildInput(icon: Icons.business, hint: "Company name (Optional)", controller: companyController),
                        const SizedBox(height: 12),
                        buildInput(icon: Icons.confirmation_number, hint: "GST / Tax No. (Optional)", controller: gstController),
                        const SizedBox(height: 12),
                      ],

                      if (isFarmer) ...[
                        buildInput(icon: Icons.business, hint: "Enter farm/company name", controller: companyController),
                        const SizedBox(height: 12),
                      ],

                      // ===== LANGUAGE =====
                      buildDropdownGeneric(
                        icon: Icons.language,
                        hint: "Select language",
                        value: selectedLanguage,
                        items: worldLanguages,
                        onChanged: (val) {
                          setState(() => selectedLanguage = val);
                        },
                      ),
                      const SizedBox(height: 12),

                      // ===== STATE =====
                      if (!isInternational)
                        buildDropdownGeneric(
                          icon: Icons.location_on,
                          hint: "Select state",
                          value: selectedState,
                          items: indianStates,
                          onChanged: (val) {
                            setState(() => selectedState = val);
                          },
                        ),

                      // ===== FARMER EXTRA FIELDS =====
                      if (isFarmer) ...[
                        const SizedBox(height: 12),
                        buildInput(icon: Icons.home, hint: "Permanent Address", controller: address1Controller),
                        const SizedBox(height: 12),
                        buildInput(icon: Icons.agriculture, hint: "Farm Address", controller: address2Controller),
                        const SizedBox(height: 12),
                        buildDropdownGeneric(
                          icon: Icons.eco,
                          hint: "Products Grown",
                          value: selectedProduct,
                          items: products,
                          onChanged: (val) {
                            setState(() => selectedProduct = val);
                          },
                        ),
                        const SizedBox(height: 12),
                        buildDropdownGeneric(
                          icon: Icons.scale,
                          hint: "Annual Production Capacity",
                          value: selectedCapacity,
                          items: capacity,
                          onChanged: (val) {
                            setState(() => selectedCapacity = val);
                          },
                        ),
                      ],
                      const SizedBox(height: 20),

                      // ===== CREATE BUTTON =====
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2E7D32),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: _isLoading ? null : _handleRegister,
                          child: _isLoading 
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                              )
                            : const Text(
                                "Create Account",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.8,
                                ),
                              ),
                        ),
                      ),

                      const SizedBox(height: 15),
                      // ── SSO Login/Register Button ──
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFF2E7D32), width: 1.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _isLoading ? null : () async {
                            setState(() {
                              _isLoading = true;
                              _errorMessage = null;
                            });

                            String role = 'buyer';
                            if (widget.userType == 'Farmer') role = 'seller';

                            final result = await ApiService.loginWithOAuth(role: role);

                            setState(() => _isLoading = false);

                            if (result['success']) {
                              final String userName = result['data']['user']['name'] ?? 'User';
                              final String fetchedRole = result['data']['user']['role'] ?? 'buyer';
                              
                              if (mounted) {
                                if (fetchedRole == 'admin') {
                                  context.go('/admin-dashboard?userName=$userName');
                                } else {
                                  context.go('/dashboard?userName=$userName');
                                }
                              }
                            } else {
                              setState(() {
                                _errorMessage = result['message'] ?? 'OAuth Registration failed.';
                              });
                            }
                          },
                          icon: const Icon(Icons.security, color: Color(0xFF2E7D32)),
                          label: const Text(
                            "Single Sign-On (SSO)",
                            style: TextStyle(
                              fontSize: 16,
                              color: Color(0xFF2E7D32),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),

                      // ===== LOGIN REDIRECT =====
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Already have an account? "),
                          GestureDetector(
                            onTap: () {
                              context.go('/login');
                            },
                            child: const Text(
                              "Login",
                              style: TextStyle(
                                  color: Color(0xFF2E7D32),
                                  fontWeight: FontWeight.bold),
                            ),
                          )
                        ],
                      )
                    ],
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

  // ===== COUNTRY DROPDOWN =====
  Widget buildCountryDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4F7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<CountryData>(
          value: selectedCountry,
          isExpanded: true,
          hint: Row(
            children: const [
              Icon(Icons.flag, color: Color(0xFF2E7D32)),
              SizedBox(width: 6),
              Text("Select country"),
            ],
          ),
          items: countries.map((c) {
            return DropdownMenuItem(value: c, child: Text(c.name));
          }).toList(),
          onChanged: (val) {
            setState(() {
              selectedCountry = val;
              selectedPhoneCodeCountry = val; // Auto-fill phone code
            });
          },
        ),
      ),
    );
  }

  // ===== INPUT FIELD =====
  Widget buildInput({
    required IconData icon, 
    required String hint, 
    TextEditingController? controller,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.grey),
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFF2F4F7),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        suffixIcon: suffixIcon,
      ),
    );
  }

  // ===== GENERIC DROPDOWN =====
  Widget buildDropdownGeneric({
    required IconData icon,
    required String hint,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4F7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          hint: Row(
            children: [
              Icon(icon, color: const Color(0xFF2E7D32)),
              const SizedBox(width: 8),
              Text(hint),
            ],
          ),
          items: items.map((e) {
            return DropdownMenuItem(value: e, child: Text(e));
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

// ===== REMOVE BLUE GLOW EFFECT =====
class NoGlowScrollBehavior extends ScrollBehavior {
  @override
  Widget buildOverscrollIndicator(
      BuildContext context, Widget child, ScrollableDetails details) {
    return child;
  }
}
