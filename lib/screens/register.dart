import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'create_account_page.dart';

class RegisterAsPage extends StatefulWidget {
  const RegisterAsPage({super.key});

  @override
  State<RegisterAsPage> createState() => _RegisterAsPageState();
}

class _RegisterAsPageState extends State<RegisterAsPage> {
  int selectedIndex = 0; // Default = Domestic

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 40),

            Image.asset("assets/logo.png", height: 80),

            const SizedBox(height: 10),

            const Text(
              "SHASTIKA GLOBAL IMPEX",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1B5E20),
              ),
            ),

            const Text(
              "PRIVATE LIMITED",
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF1B5E20),
              ),
            ),

            const SizedBox(height: 20),

            // Step indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Step 1/2"),
                const SizedBox(width: 10),
                Container(
                  width: 120,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: 0.5,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF2E7D32),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            const Text(
              "Register as",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1B5E20),
              ),
            ),

            const SizedBox(height: 25),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  buildCard(
                      index: 0,
                      title: "Domestic\nBuyer",
                      image: "assets/domestic.png"),
                  buildCard(
                      index: 1,
                      title: "International\nBuyer",
                      image: "assets/international.png"),
                  buildCard(
                      index: 2,
                      title: "Farmer",
                      image: "assets/farmer.png"),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Next Button
            SizedBox(
              width: 280,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  String userType;
                  if (selectedIndex == 0) {
                    userType = "Domestic Buyer";
                  } else if (selectedIndex == 1) {
                    userType = "International Buyer";
                  } else {
                    userType = "Farmer";
                  }

                  context.push('/create-account/$userType');
                },
                child: const Text(
                  "Next",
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

            // Login back
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Already have an account? "),
                GestureDetector(
                  onTap: () => context.go('/login'),
                  child: const Text(
                    "Login",
                    style: TextStyle(
                      color: Color(0xFF2E7D32),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: Image.asset("assets/farmers.png", fit: BoxFit.cover),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // -------- Card Builder --------
  Widget buildCard(
      {required int index, required String title, required String image}) {
    bool isSelected = selectedIndex == index;

    double screenWidth = MediaQuery.of(context).size.width;
    double cardWidth = (screenWidth - 60) / 3;
    const double cardHeight = 180;
    const double imageSize = 105;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedIndex = index;
        });
      },
      child: SizedBox(
        width: cardWidth,
        height: cardHeight,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Positioned(
              top: imageSize / 2,
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 50, 10, 15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF2E7D32)
                        : Colors.transparent,
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 8,
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1B5E20),
                    fontSize: 13,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              child: SizedBox(
                width: imageSize,
                height: imageSize,
                child: Image.asset(image, fit: BoxFit.contain),
              ),
            ),
            if (isSelected)
              const Positioned(
                right: 6,
                top: 6,
                child: CircleAvatar(
                  radius: 11,
                  backgroundColor: Color(0xFF2E7D32),
                  child:
                      Icon(Icons.check, size: 15, color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
