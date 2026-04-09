import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:async';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const ShuttleApp());
}

// ==========================================
// 1. MAIN APP WIDGET
// ==========================================
class ShuttleApp extends StatelessWidget {
  const ShuttleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ShuttleX',
      theme: ThemeData(scaffoldBackgroundColor: const Color(0xFFF2FAF5)),
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        scrollbars: false,
      ),
      home: const SplashScreen(),
    );
  }
}

// ==========================================
// 1A. THE SPLASH SCREEN
// ==========================================
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const AuthWrapper()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1B5E20), Color(0xFF4CAF50)],
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 160,
              width: 160,
              decoration: BoxDecoration(
                color: const Color(0xFF004D40),
                borderRadius: BorderRadius.circular(40),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(40),
                child: Image.asset('assets/logo.jpg', fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              "ShuttleX",
              style: TextStyle(
                color: Colors.white,
                fontSize: 42,
                fontWeight: FontWeight.bold,
                letterSpacing: 2.0,
                shadows: [
                  Shadow(
                    color: Colors.black54,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              "Effortless commuting, real-time tracking.",
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 40),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 1B. AUTH WRAPPER
// ==========================================
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFF1B5E20)),
            ),
          );
        }
        if (snapshot.hasData) {
          return const RoleCheckPage();
        }
        return const GetStartedPage();
      },
    );
  }
}

// ==========================================
// 2. ROLE CHECKER PAGE
// ==========================================
class RoleCheckPage extends StatelessWidget {
  const RoleCheckPage({super.key});

  @override
  Widget build(BuildContext context) {
    User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const GetStartedPage();
    }

    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFF1B5E20)),
            ),
          );
        }

        if (snapshot.hasData && snapshot.data!.exists) {
          Map<String, dynamic> userData =
              snapshot.data!.data() as Map<String, dynamic>;
          String role = userData['role'] ?? 'student';

          if (role == 'admin') {
            return const AdminDashboardPage();
          } else {
            return const DashboardPage();
          }
        }
        return const GetStartedPage();
      },
    );
  }
}

// ==========================================
// 3. GET STARTED PAGE
// ==========================================
class GetStartedPage extends StatelessWidget {
  const GetStartedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1B5E20), Color(0xFF4CAF50)],
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
          ),
        ),
        child: Stack(
          children: [
            SizedBox(
              width: double.infinity,
              child: SingleChildScrollView(
                child: SizedBox(
                  height: MediaQuery.of(context).size.height,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 60),
                      Container(
                        height: 170,
                        width: 170,
                        decoration: BoxDecoration(
                          color: const Color(0xFF004D40),
                          borderRadius: BorderRadius.circular(40),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(40),
                          child: Image.asset(
                            'assets/logo.jpg',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      const Text(
                        "ShuttleX",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                          shadows: [
                            Shadow(
                              color: Colors.black54,
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "Effortless commuting, real-time tracking.",
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      const SizedBox(height: 50),
                      ElevatedButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginPage(),
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF1B5E20),
                          minimumSize: const Size(180, 50),
                          elevation: 10,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text(
                          "LOGIN",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SignUpPage(),
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF1B5E20),
                          minimumSize: const Size(180, 50),
                          elevation: 10,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text(
                          "SIGN UP",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 20,
              right: 20,
              child: Image.asset(
                'assets/nsbm_logo.png',
                height: 45,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 4. LOGIN PAGE
// ==========================================
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  Future<void> _login() async {
    try {
      showDialog(
        context: context,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      if (mounted) Navigator.pop(context);
      if (mounted)
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const RoleCheckPage()),
        );
    } on FirebaseAuthException catch (e) {
      if (mounted) Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? 'An error occurred during login')),
      );
    }
  }

  void _showForgotPasswordDialog() {
    final TextEditingController resetEmailController = TextEditingController(
      text: _emailController.text,
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            "Reset Password",
            style: TextStyle(
              color: Color(0xFF1B5E20),
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Enter your email address and we will send you a secure link to reset your password.",
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: resetEmailController,
                decoration: InputDecoration(
                  labelText: "Email Address",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  prefixIcon: const Icon(Icons.email, color: Color(0xFF1B5E20)),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () async {
                String email = resetEmailController.text.trim();
                if (email.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Please enter an email address."),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }
                Navigator.pop(context);
                try {
                  await FirebaseAuth.instance.sendPasswordResetEmail(
                    email: email,
                  );
                  if (mounted)
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Password reset link sent! Check your email.',
                        ),
                        backgroundColor: Colors.green,
                      ),
                    );
                } on FirebaseAuthException catch (e) {
                  if (mounted)
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(e.message ?? 'An error occurred'),
                        backgroundColor: Colors.red,
                      ),
                    );
                }
              },
              child: const Text(
                "Send Link",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Color(0xFFEEF9F1), Color(0xFFDFF3E6)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipPath(
                clipper: WavyHeaderClipper(),
                child: Container(
                  height: 250,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF1B5E20), Color(0xFF4CAF50)],
                      begin: Alignment.bottomLeft,
                      end: Alignment.topRight,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 80.0, left: 30.0),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios,
                            color: Colors.white,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Text(
                          "WELCOME BACK",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            decorationColor: Colors.white,
                            decorationThickness: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Email Address:",
                      style: TextStyle(
                        color: Color(0xFF1B5E20),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildShadowedTextField(
                      hint: "Enter your Email",
                      isPassword: false,
                      controller: _emailController,
                    ),
                    const SizedBox(height: 25),
                    const Text(
                      "Password:",
                      style: TextStyle(
                        color: Color(0xFF1B5E20),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildShadowedTextField(
                      hint: "Enter your Password",
                      isPassword: true,
                      controller: _passwordController,
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _showForgotPasswordDialog,
                        child: const Text(
                          "Forgot your Password ?",
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                    Center(
                      child: ElevatedButton(
                        onPressed: _login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7D32),
                          minimumSize: const Size(250, 50),
                          elevation: 5,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text(
                          "LOGIN",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "Don't have an account ? ",
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SignUpPage(),
                            ),
                          ),
                          child: const Text(
                            "Sign Up",
                            style: TextStyle(
                              color: Color(0xFF2E7D32),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShadowedTextField({
    required String hint,
    required bool isPassword,
    TextEditingController? controller,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.grey),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 15,
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 5. SIGN UP PAGE (UPDATED WITH GENDER)
// ==========================================
class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _studentIdController = TextEditingController();
  final TextEditingController _nicController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  String _selectedGender = 'None'; // Gender Selection

  Future<void> _signUp() async {
    try {
      showDialog(
        context: context,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          );

      await FirebaseFirestore.instance
          .collection('users')
          .doc(userCredential.user!.uid)
          .set({
            'fullName': _fullNameController.text.trim(),
            'email': _emailController.text.trim(),
            'studentId': _studentIdController.text.trim(),
            'nic': _nicController.text.trim(),
            'address': _addressController.text.trim(),
            'phone': _phoneController.text.trim(),
            'gender': _selectedGender,
            'createdAt': DateTime.now(),
            'payments': {},
            'role': 'student',
          });

      if (mounted) Navigator.pop(context);
      if (mounted)
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const RoleCheckPage()),
        );
    } on FirebaseAuthException catch (e) {
      if (mounted) Navigator.pop(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message ?? 'An error occurred')));
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _studentIdController.dispose();
    _nicController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Color(0xFFEEF9F1), Color(0xFFDFF3E6)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipPath(
                clipper: WavyHeaderClipper(),
                child: Container(
                  height: 250,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF1B5E20), Color(0xFF4CAF50)],
                      begin: Alignment.bottomLeft,
                      end: Alignment.topRight,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 80.0, left: 30.0),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios,
                            color: Colors.white,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Text(
                          "CREATE ACCOUNT",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Full Name:",
                      style: TextStyle(
                        color: Color(0xFF1B5E20),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildShadowedTextField(
                      hint: "Enter your Full Name",
                      isPassword: false,
                      controller: _fullNameController,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      "Email Address:",
                      style: TextStyle(
                        color: Color(0xFF1B5E20),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildShadowedTextField(
                      hint: "Enter your Email",
                      isPassword: false,
                      controller: _emailController,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      "Create Password:",
                      style: TextStyle(
                        color: Color(0xFF1B5E20),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildShadowedTextField(
                      hint: "Create a New Password",
                      isPassword: true,
                      controller: _passwordController,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      "Student ID (NSBM):",
                      style: TextStyle(
                        color: Color(0xFF1B5E20),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildShadowedTextField(
                      hint: "Enter your Student ID",
                      isPassword: false,
                      controller: _studentIdController,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      "National ID (NIC):",
                      style: TextStyle(
                        color: Color(0xFF1B5E20),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildShadowedTextField(
                      hint: "Enter your NIC Number",
                      isPassword: false,
                      controller: _nicController,
                    ),
                    const SizedBox(height: 15),

                    const Text(
                      "Gender:",
                      style: TextStyle(
                        color: Color(0xFF1B5E20),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedGender,
                          isExpanded: true,
                          icon: const Icon(
                            Icons.arrow_drop_down,
                            color: Color(0xFF1B5E20),
                          ),
                          items: <String>['None', 'Male', 'Female'].map((
                            String value,
                          ) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(
                                value,
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 16,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            setState(() {
                              _selectedGender = newValue!;
                            });
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),

                    const Text(
                      "Address:",
                      style: TextStyle(
                        color: Color(0xFF1B5E20),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildShadowedTextField(
                      hint: "Enter your Address",
                      isPassword: false,
                      controller: _addressController,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      "Phone Number:",
                      style: TextStyle(
                        color: Color(0xFF1B5E20),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildShadowedTextField(
                      hint: "Enter your Phone Number",
                      isPassword: false,
                      controller: _phoneController,
                    ),
                    const SizedBox(height: 30),
                    Center(
                      child: ElevatedButton(
                        onPressed: _signUp,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7D32),
                          minimumSize: const Size(250, 50),
                          elevation: 5,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text(
                          "SIGN UP",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShadowedTextField({
    required String hint,
    required bool isPassword,
    TextEditingController? controller,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.grey),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 15,
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 6. DASHBOARD PAGE (STUDENT) - MODERN UI
// ==========================================
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String _userName = 'Student';

  @override
  void initState() {
    super.initState();
    _fetchUserName();
  }

  Future<void> _fetchUserName() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        DocumentSnapshot userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        if (userDoc.exists) {
          setState(() {
            _userName = userDoc['fullName'] ?? 'Student';
          });
        }
      }
    } catch (e) {
      debugPrint("Error fetching name: $e");
    }
  }

  Widget _buildProfileRowCardWidget(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ProfilePage()),
      ),
      child: Container(
        width: double.infinity,
        height: 165,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.white, width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x221B5E20),
              blurRadius: 15,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 70,
                width: 70,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white70.withOpacity(0.5),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                    BoxShadow(
                      color: Colors.white.withOpacity(0.8),
                      blurRadius: 8,
                      offset: const Offset(0, -3),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image(
                    fit: BoxFit.cover,
                    image: NetworkImage(
                      'https://ui-avatars.com/api/?name=${Uri.encodeComponent(_userName)}&background=1B5E20&color=fff&size=128&bold=true',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Your Profile",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF1B5E20),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                "View and Edit Your Info",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernCardWidget({
    required String title,
    required String subtitle,
    required String imagePath,
    required VoidCallback onTap,
    Color borderColor = const Color(0xFF4CAF50),
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.white, width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x221B5E20),
              blurRadius: 15,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 65,
                width: 65,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white70.withOpacity(0.5),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                    BoxShadow(
                      color: Colors.white.withOpacity(0.8),
                      blurRadius: 8,
                      offset: const Offset(0, -3),
                    ),
                  ],
                  image: DecorationImage(
                    image: AssetImage(imagePath),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF1B5E20),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> gridItemsData = [
      {
        "title": "Shuttle Service",
        "subtitle": "Track & Live Route",
        "imagePath": 'assets/shuttle.jpg',
        "borderColor": Colors.blue,
        "onTap": () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ShuttleServicePage()),
        ),
      },
      {
        "title": "About Us",
        "subtitle": "University Shuttle info",
        "imagePath": 'assets/aboutus.jpg',
        "borderColor": const Color(0xFF4CAF50),
        "onTap": () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AboutUsPage()),
        ),
      },
      {
        "title": "Logout",
        "subtitle": "Sign Out of App",
        "imagePath": 'assets/logout.jpg',
        "borderColor": const Color(0xFF4CAF50),
        "onTap": () async {
          await FirebaseAuth.instance.signOut();
          if (context.mounted)
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const GetStartedPage()),
              (route) => false,
            );
        },
      },
      {
        "title": "Delete Account",
        "subtitle": "Remove Account",
        "imagePath": 'assets/delete.jpg',
        "borderColor": const Color(0xFF4CAF50),
        "onTap": () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const DeleteAccountPage()),
        ),
      },
    ];

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Color(0xFFEEF9F1), Color(0xFFDFF3E6)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            ClipPath(
              clipper: WavyHeaderClipper(),
              child: Container(
                height: 200,
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1B5E20), Color(0xFF4CAF50)],
                    begin: Alignment.bottomLeft,
                    end: Alignment.topRight,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(
                    top: 60.0,
                    left: 30.0,
                    right: 30.0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "ShuttleX",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            "Welcome back, $_userName",
                            style: const TextStyle(
                              color: Color.fromARGB(255, 255, 255, 255),
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        height: 55,
                        width: 55,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: Image.asset(
                            'assets/logo.jpg',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.all(25.0),
                  child: Column(
                    children: [
                      _buildProfileRowCardWidget(context),
                      const SizedBox(height: 25.0),
                      GridView.builder(
                        padding: EdgeInsets.zero,
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 15.0,
                              mainAxisSpacing: 15.0,
                              childAspectRatio: 170 / 165,
                            ),
                        itemCount: gridItemsData.length,
                        itemBuilder: (context, index) {
                          final data = gridItemsData[index];
                          return _buildModernCardWidget(
                            title: data["title"],
                            subtitle: data["subtitle"],
                            imagePath: data["imagePath"],
                            onTap: data["onTap"],
                            borderColor: data["borderColor"],
                          );
                        },
                      ),
                      const SizedBox(height: 40.0),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 7. ADMIN DASHBOARD PAGE
// ==========================================
class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  void _updateBusStatus(
    BuildContext context,
    String city,
    String status,
  ) async {
    try {
      await FirebaseFirestore.instance.collection('routes').doc(city).set({
        'busStatus': status,
      }, SetOptions(merge: true));
      if (context.mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$city updated to: $status'),
            backgroundColor: Colors.green,
          ),
        );
    } catch (e) {
      if (context.mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
    }
  }

  void _updateCrowdLevel(
    BuildContext context,
    String city,
    String level,
  ) async {
    try {
      await FirebaseFirestore.instance.collection('routes').doc(city).set({
        'crowdLevel': level,
      }, SetOptions(merge: true));
      if (context.mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$city crowd level updated to: $level'),
            backgroundColor: Colors.green,
          ),
        );
    } catch (e) {
      if (context.mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<String> cities = [
      'KANDY',
      'PANADURA',
      'KADAWATHA',
      'GAMPAHA',
      'KALUTARA',
      'GALLE',
      'KURUNEGALA',
      'MATARA',
      'NEGAMBO',
      'MATHUGAMA',
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Admin Control Panel",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1B5E20),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted)
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const GetStartedPage(),
                  ),
                );
            },
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(15),
        itemCount: cities.length,
        itemBuilder: (context, index) {
          String city = cities[index];
          return Card(
            elevation: 3,
            margin: const EdgeInsets.only(bottom: 15),
            child: Padding(
              padding: const EdgeInsets.all(15.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    city,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B5E20),
                    ),
                  ),
                  const SizedBox(height: 15),

                  const Text(
                    "Update Bus Status:",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                        onPressed: () =>
                            _updateBusStatus(context, city, 'On Time'),
                        child: const Text(
                          "On Time",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                        ),
                        onPressed: () =>
                            _updateBusStatus(context, city, 'Delayed'),
                        child: const Text(
                          "Delayed",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                        ),
                        onPressed: () =>
                            _updateBusStatus(context, city, 'Departed'),
                        child: const Text(
                          "Departed",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                        onPressed: () =>
                            _updateBusStatus(context, city, 'Cancelled'),
                        child: const Text(
                          "Cancelled",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    "Update Crowd Level:",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                        onPressed: () =>
                            _updateCrowdLevel(context, city, 'Low'),
                        child: const Text(
                          "Low",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                        ),
                        onPressed: () =>
                            _updateCrowdLevel(context, city, 'Medium'),
                        child: const Text(
                          "Medium",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                        onPressed: () =>
                            _updateCrowdLevel(context, city, 'High'),
                        child: const Text(
                          "High",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF004D40),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      icon: const Icon(Icons.location_on, color: Colors.white),
                      label: const Text(
                        "Simulate Live Tracking",
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AdminMapPage(cityName: city),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ==========================================
// 7B. ADMIN LIVE MAP CONTROLLER
// ==========================================
class AdminMapPage extends StatefulWidget {
  final String cityName;
  const AdminMapPage({super.key, required this.cityName});

  @override
  State<AdminMapPage> createState() => _AdminMapPageState();
}

class _AdminMapPageState extends State<AdminMapPage> {
  LatLng? _currentBusPosition;

  @override
  void initState() {
    super.initState();
    _currentBusPosition = _getDefaultCoordinates(widget.cityName);
  }

  LatLng _getDefaultCoordinates(String cityName) {
    switch (cityName.toUpperCase()) {
      case 'PANADURA':
        return const LatLng(6.7135, 79.9003);
      case 'KADAWATHA':
        return const LatLng(7.0016, 79.9497);
      case 'GAMPAHA':
        return const LatLng(7.0873, 79.9992);
      case 'KALUTARA':
        return const LatLng(6.5854, 79.9607);
      case 'GALLE':
        return const LatLng(6.0535, 80.2210);
      case 'KURUNEGALA':
        return const LatLng(7.4863, 80.3647);
      case 'MATARA':
        return const LatLng(5.9549, 80.5353);
      case 'NEGAMBO':
        return const LatLng(7.2084, 79.8362);
      case 'MATHUGAMA':
        return const LatLng(6.5222, 80.1136);
      case 'KANDY':
      default:
        return const LatLng(7.2906, 80.6337);
    }
  }

  void _updateLiveLocation(LatLng newLocation) async {
    setState(() {
      _currentBusPosition = newLocation;
    });

    try {
      await FirebaseFirestore.instance
          .collection('routes')
          .doc(widget.cityName)
          .set({
            'busLat': newLocation.latitude,
            'busLng': newLocation.longitude,
          }, SetOptions(merge: true));
    } catch (e) {
      debugPrint("Error updating live location: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "${widget.cityName} - Live Tracker",
          style: const TextStyle(color: Colors.white, fontSize: 18),
        ),
        backgroundColor: const Color(0xFF1B5E20),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _currentBusPosition!,
              zoom: 14,
            ),
            onTap: _updateLiveLocation,
            markers: {
              Marker(
                markerId: const MarkerId('admin_bus'),
                position: _currentBusPosition!,
                infoWindow: const InfoWindow(title: 'Bus Location'),
                icon: BitmapDescriptor.defaultMarkerWithHue(
                  BitmapDescriptor.hueGreen,
                ),
              ),
            },
          ),
          Positioned(
            top: 20,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: const Text(
                "Tap anywhere on the map to move the bus. Students will see the pin move instantly on their screens!",
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// 8. PROFILE PAGE (MODERN UI UPGRADE)
// ==========================================
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isLoading = true;
  String _fullName = '';
  String _studentId = '';
  String _nic = '';
  String _address = '';
  String _email = '';

  @override
  void initState() {
    super.initState();
    _fetchUserProfile();
  }

  Future<void> _fetchUserProfile() async {
    try {
      String? uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        DocumentSnapshot userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .get();
        if (userDoc.exists) {
          Map<String, dynamic> data = userDoc.data() as Map<String, dynamic>;
          setState(() {
            _fullName = data['fullName'] ?? 'Unknown User';
            _studentId = data['studentId'] ?? 'N/A';
            _nic = data['nic'] ?? 'N/A';
            _address = data['address'] ?? 'N/A';
            _email = data['email'] ?? 'N/A';
          });
        }
      }
    } catch (e) {
      debugPrint("Error fetching data: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Color(0xFFEEF9F1), Color(0xFFDFF3E6)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF1B5E20)),
              )
            : SingleChildScrollView(
                child: Column(
                  children: [
                    ClipPath(
                      clipper: WavyHeaderClipper(),
                      child: Container(
                        height: 200,
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF1B5E20), Color(0xFF4CAF50)],
                            begin: Alignment.bottomLeft,
                            end: Alignment.topRight,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.only(top: 80.0, left: 20.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.arrow_back_ios,
                                  color: Colors.white,
                                ),
                                onPressed: () => Navigator.pop(context),
                              ),
                              const Padding(
                                padding: EdgeInsets.only(top: 4.0),
                                child: Text(
                                  "PROFILE",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 26,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // LARGE PROFILE PICTURE AVATAR
                    CircleAvatar(
                      radius: 80,
                      child: ClipOval(
                        child: Image.network(
                          'https://ui-avatars.com/api/?name=${Uri.encodeComponent(_fullName)}&background=1B5E20&color=fff&size=256&bold=true',
                          fit: BoxFit.cover,
                          width: 160,
                          height: 160,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                color: const Color(0xFFE8F5E9),
                                alignment: Alignment.center,
                                child: Text(
                                  _fullName.isNotEmpty
                                      ? _fullName.substring(0, 1)
                                      : "P",
                                  style: const TextStyle(
                                    fontSize: 72,
                                    color: Color(0xFF1B5E20),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),

                    // USER NAME TITLE
                    Text(
                      _fullName.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF1B5E20),
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 30),

                    // SLEEK INFO CARD
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 25.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _buildModernProfileItem(
                            Icons.person,
                            "Full Name",
                            _fullName,
                          ),
                          _buildDivider(),
                          _buildModernProfileItem(
                            Icons.badge,
                            "Student ID (NSBM)",
                            _studentId,
                          ),
                          _buildDivider(),
                          _buildModernProfileItem(
                            Icons.credit_card,
                            "National ID (NIC)",
                            _nic,
                          ),
                          _buildDivider(),
                          _buildModernProfileItem(
                            Icons.location_on,
                            "Address",
                            _address,
                          ),
                          _buildDivider(),
                          _buildModernProfileItem(
                            Icons.email,
                            "Email Address",
                            _email,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 35),

                    // OUTLINED BUTTON (WHITE WITH GREEN BORDER)
                    ElevatedButton.icon(
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EditProfilePage(
                              currentName: _fullName,
                              currentStudentId: _studentId,
                              currentNic: _nic,
                              currentAddress: _address,
                              currentEmail: _email,
                            ),
                          ),
                        );
                        if (result == true) {
                          setState(() => _isLoading = true);
                          _fetchUserProfile();
                        }
                      },
                      icon: const Icon(Icons.edit, size: 18),
                      label: const Text(
                        "Edit Profile",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white, // White Background
                        foregroundColor: const Color(
                          0xFF1B5E20,
                        ), // Green Text & Icon
                        side: const BorderSide(
                          color: Color(0xFF1B5E20), // Green Border
                          width: 1.5,
                        ),
                        minimumSize: const Size(220, 50),
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                    ),
                    const SizedBox(height: 50),
                  ],
                ),
              ),
      ),
    );
  }

  // HELPER METHOD FOR MODERN LIST TILES
  Widget _buildModernProfileItem(IconData icon, String title, String value) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFF1B5E20).withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: const Color(0xFF1B5E20), size: 22),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          color: Colors.grey,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4.0),
        child: Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // HELPER METHOD FOR DIVIDERS
  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Divider(color: Colors.grey.shade200, height: 1, thickness: 1),
    );
  }
}

// ==========================================
// 9. SHUTTLE SERVICE PAGE
// ==========================================
class ShuttleServicePage extends StatelessWidget {
  const ShuttleServicePage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> cityData = [
      {"name": "KANDY", "image": "assets/kandy.jpg"},
      {"name": "PANADURA", "image": "assets/panadura.jpg"},
      {"name": "KADAWATHA", "image": "assets/kadawatha.jpg"},
      {"name": "GAMPAHA", "image": "assets/gampaha.jpg"},
      {"name": "KALUTARA", "image": "assets/kalutara.jpg"},
      {"name": "GALLE", "image": "assets/galle.jpg"},
      {"name": "KURUNEGALA", "image": "assets/kurunegala.jpg"},
      {"name": "MATARA", "image": "assets/matara.jpg"},
      {"name": "NEGAMBO", "image": "assets/negambo.jpg"},
      {"name": "MATHUGAMA", "image": "assets/mathugama.jpg"},
    ];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/ella.jpg'),
            fit: BoxFit.cover,
            opacity: 0.5,
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              ClipPath(
                clipper: WavyHeaderClipper(),
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF1B5E20), Color(0xFF4CAF50)],
                      begin: Alignment.bottomLeft,
                      end: Alignment.topRight,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 80.0, left: 20.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios,
                            color: Colors.white,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(top: 4.0),
                          child: Text(
                            "SHUTTLE SERVICE",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              ...cityData.map(
                (city) =>
                    _buildCityCard(context, city["name"]!, city["image"]!),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCityCard(
    BuildContext context,
    String cityName,
    String imagePath,
  ) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CityDetailsPage(cityName: cityName),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 25.0),
        child: Column(
          children: [
            Container(
              height: 80,
              width: 250,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
                image: DecorationImage(
                  image: AssetImage(imagePath),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              cityName,
              style: const TextStyle(
                color: Color(0xFF1B5E20),
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 10. CUSTOM CLIPPER FOR WAVY HEADER
// ==========================================
class WavyHeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height - 60);
    var firstControlPoint = Offset(size.width / 4, size.height);
    var firstEndPoint = Offset(size.width / 2.25, size.height - 30);
    path.quadraticBezierTo(
      firstControlPoint.dx,
      firstControlPoint.dy,
      firstEndPoint.dx,
      firstEndPoint.dy,
    );
    var secondControlPoint = Offset(
      size.width - (size.width / 3.25),
      size.height - 80,
    );
    var secondEndPoint = Offset(size.width, size.height - 40);
    path.quadraticBezierTo(
      secondControlPoint.dx,
      secondControlPoint.dy,
      secondEndPoint.dx,
      secondEndPoint.dy,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

// ==========================================
// 11. EDIT PROFILE PAGE
// ==========================================
class EditProfilePage extends StatefulWidget {
  final String currentName,
      currentStudentId,
      currentNic,
      currentAddress,
      currentEmail;
  const EditProfilePage({
    super.key,
    required this.currentName,
    required this.currentStudentId,
    required this.currentNic,
    required this.currentAddress,
    required this.currentEmail,
  });
  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late TextEditingController _nameController;
  late TextEditingController _addressController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);
    _addressController = TextEditingController(text: widget.currentAddress);
  }

  Future<void> _saveChanges() async {
    setState(() => _isSaving = true);
    try {
      String? uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        await FirebaseFirestore.instance.collection('users').doc(uid).update({
          'fullName': _nameController.text.trim(),
          'address': _addressController.text.trim(),
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile Updated Successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
        }
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving: $e'),
            backgroundColor: Colors.red,
          ),
        );
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Color(0xFFEEF9F1), Color(0xFFDFF3E6)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              ClipPath(
                clipper: WavyHeaderClipper(),
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF1B5E20), Color(0xFF4CAF50)],
                      begin: Alignment.bottomLeft,
                      end: Alignment.topRight,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 80.0, left: 20.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios,
                            color: Colors.white,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(top: 4.0),
                          child: Text(
                            "EDIT PROFILE",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Full Name:",
                      style: TextStyle(
                        color: Color(0xFF1B5E20),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildEditableField(controller: _nameController),
                    const SizedBox(height: 15),
                    const Text(
                      "Address:",
                      style: TextStyle(
                        color: Color(0xFF1B5E20),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildEditableField(
                      controller: _addressController,
                      isMultiline: true,
                    ),
                    const SizedBox(height: 25),
                    const Divider(color: Colors.grey),
                    const SizedBox(height: 10),
                    const Text(
                      "University Details (Cannot be changed)",
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      "Email Address:",
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildLockedField(widget.currentEmail),
                    const SizedBox(height: 15),
                    const Text(
                      "Student ID (NSBM):",
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildLockedField(widget.currentStudentId),
                    const SizedBox(height: 30),
                    Center(
                      child: _isSaving
                          ? const CircularProgressIndicator(
                              color: Color(0xFF1B5E20),
                            )
                          : ElevatedButton(
                              onPressed: _saveChanges,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2E7D32),
                                minimumSize: const Size(250, 50),
                                elevation: 5,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                              child: const Text(
                                "SAVE CHANGES",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEditableField({
    required TextEditingController controller,
    bool isMultiline = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        maxLines: isMultiline ? 3 : 1,
        decoration: const InputDecoration(
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        ),
      ),
    );
  }

  Widget _buildLockedField(String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Text(
        value,
        style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
      ),
    );
  }
}

// ==========================================
// 12. DELETE ACCOUNT PAGE
// ==========================================
class DeleteAccountPage extends StatefulWidget {
  const DeleteAccountPage({super.key});
  @override
  State<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

class _DeleteAccountPageState extends State<DeleteAccountPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isDeleting = false;

  Future<void> _deleteAccount() async {
    setState(() => _isDeleting = true);
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        AuthCredential credential = EmailAuthProvider.credential(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
        await user.reauthenticateWithCredential(credential);
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .delete();
        await user.delete();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Account permanently deleted.'),
              backgroundColor: Colors.red,
            ),
          );
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const GetStartedPage()),
            (Route<dynamic> route) => false,
          );
        }
      }
    } on FirebaseAuthException catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.message}'),
            backgroundColor: Colors.red,
          ),
        );
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Color(0xFFEEF9F1), Color(0xFFDFF3E6)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipPath(
                clipper: WavyHeaderClipper(),
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFD32F2F), Color(0xFFE53935)],
                      begin: Alignment.bottomLeft,
                      end: Alignment.topRight,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 80.0, left: 20.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios,
                            color: Colors.white,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(top: 4.0),
                          child: Text(
                            "DELETE ACCOUNT",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 30.0),
                child: Text(
                  "Warning: This action is permanent. To verify it is you, please enter your email and password.",
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 30),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Email Address:",
                      style: TextStyle(
                        color: Color(0xFF1B5E20),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildShadowedTextField(
                      "Enter your Email",
                      false,
                      _emailController,
                    ),
                    const SizedBox(height: 25),
                    const Text(
                      "Password:",
                      style: TextStyle(
                        color: Color(0xFF1B5E20),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildShadowedTextField(
                      "Enter your Password",
                      true,
                      _passwordController,
                    ),
                    const SizedBox(height: 50),
                    Center(
                      child: _isDeleting
                          ? const CircularProgressIndicator(color: Colors.red)
                          : ElevatedButton(
                              onPressed: _deleteAccount,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFD32F2F),
                                minimumSize: const Size(250, 50),
                                elevation: 5,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              ),
                              child: const Text(
                                "PERMANENTLY DELETE",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShadowedTextField(
    String hint,
    bool isPassword,
    TextEditingController controller,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.grey),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 15,
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 13. DYNAMIC CITY DETAILS PAGE (UPDATED UI)
// ==========================================
class CityDetailsPage extends StatefulWidget {
  final String cityName;

  const CityDetailsPage({super.key, required this.cityName});

  @override
  State<CityDetailsPage> createState() => _CityDetailsPageState();
}

class _CityDetailsPageState extends State<CityDetailsPage> {
  StreamSubscription<DocumentSnapshot>? _routeSubscription;

  bool _isLoading = true;

  String _morningTime = 'Not Scheduled';

  String _eveningTime = 'Not Scheduled';

  String _crowdLevel = 'Unknown';

  String _busStatus = 'Unknown';

  String _contactNo = 'N/A';

  double? _busLat;

  double? _busLng;

  String _paymentStatus = 'Pending';

  bool _isPaymentLoading = false;

  @override
  void initState() {
    super.initState();

    _fetchUserPaymentStatus();

    _startLiveRouteStream();
  }

  void _startLiveRouteStream() {
    _routeSubscription = FirebaseFirestore.instance
        .collection('routes')
        .doc(widget.cityName)
        .snapshots()
        .listen(
          (snapshot) {
            if (snapshot.exists && mounted) {
              Map<String, dynamic> data =
                  snapshot.data() as Map<String, dynamic>;

              setState(() {
                _morningTime = data['morningTime'] ?? 'Not Scheduled';

                _eveningTime = data['eveningTime'] ?? 'Not Scheduled';

                _crowdLevel = data['crowdLevel'] ?? 'Unknown';

                _busStatus = data['busStatus'] ?? 'Unknown';

                _contactNo = data['contactNo'] ?? 'N/A';

                _busLat = data['busLat'];

                _busLng = data['busLng'];

                _isLoading = false;
              });
            } else {
              if (mounted) setState(() => _isLoading = false);
            }
          },
          onError: (error) {
            debugPrint("Live Stream Error: $error");

            if (mounted) setState(() => _isLoading = false);
          },
        );
  }

  @override
  void dispose() {
    _routeSubscription?.cancel();

    super.dispose();
  }

  Future<void> _fetchUserPaymentStatus() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        DocumentSnapshot userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (userDoc.exists) {
          Map<String, dynamic> data = userDoc.data() as Map<String, dynamic>;

          Map<String, dynamic> payments = data['payments'] ?? {};

          setState(() {
            _paymentStatus = payments[widget.cityName] ?? 'Pending';
          });
        }
      }
    } catch (e) {
      debugPrint("Error fetching payment status: $e");
    }
  }

  // --- NEW: UPDATED PAYMENT DIALOG WITH PASS TYPE SELECTION ---

  void _showPaymentDialog() {
    String selectedPassType = 'Monthly Pass'; // Default choice

    showDialog(
      context: context,

      builder: (context) {
        // StatefulBuilder allows the dropdown to update without closing the dialog

        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),

              title: const Text(
                "Secure Payment",

                style: TextStyle(
                  color: Color(0xFF1B5E20),

                  fontWeight: FontWeight.bold,
                ),
              ),

              content: Column(
                mainAxisSize: MainAxisSize.min,

                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  const Text(
                    "Select Pass Type",

                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),

                  const SizedBox(height: 10),

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),

                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade400),

                      borderRadius: BorderRadius.circular(10),
                    ),

                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedPassType,

                        isExpanded: true,

                        items: ['Monthly Pass', 'Single Trip'].map((
                          String value,
                        ) {
                          String displayPrice = value == 'Monthly Pass'
                              ? 'Rs. 5000'
                              : 'Rs. 200';

                          return DropdownMenuItem<String>(
                            value: value,

                            child: Text('$value ($displayPrice)'),
                          );
                        }).toList(),

                        onChanged: (newValue) {
                          setStateDialog(() {
                            selectedPassType = newValue!;
                          });
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  TextField(
                    decoration: InputDecoration(
                      labelText: "Card Number",

                      hintText: "1234 5678 9101 1121",

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),

                      prefixIcon: const Icon(Icons.credit_card),
                    ),

                    keyboardType: TextInputType.number,
                  ),

                  const SizedBox(height: 15),

                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            labelText: "Expiry",

                            hintText: "MM/YY",

                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            labelText: "CVV",

                            hintText: "123",

                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),

                          obscureText: true,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),

                  child: const Text(
                    "Cancel",

                    style: TextStyle(color: Colors.grey),
                  ),
                ),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),

                  onPressed: () {
                    Navigator.pop(context);

                    _processPayment(selectedPassType); // Pass the selection
                  },

                  child: const Text(
                    "Pay Now",

                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // --- NEW: UPDATED PROCESS PAYMENT TO HANDLE TYPE ---

  Future<void> _processPayment(String passType) async {
    setState(() => _isPaymentLoading = true);

    await Future.delayed(const Duration(seconds: 2));

    try {
      User? user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        // Save the specific pass type ('Monthly Pass' or 'Single Trip')

        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'payments': {widget.cityName: passType},
        }, SetOptions(merge: true));

        if (mounted) {
          setState(() {
            _paymentStatus = passType;

            _isPaymentLoading = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Payment Successful! Pass Activated.'),

              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      setState(() => _isPaymentLoading = false);

      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment Failed: $e'),

            backgroundColor: Colors.red,
          ),
        );
    }
  }

  LatLng _getCityCenterFallback(String cityName) {
    switch (cityName.toUpperCase()) {
      case 'PANADURA':
        return const LatLng(6.7135, 79.9003);

      case 'KADAWATHA':
        return const LatLng(7.0016, 79.9497);

      case 'GAMPAHA':
        return const LatLng(7.0873, 79.9992);

      case 'KALUTARA':
        return const LatLng(6.5854, 79.9607);

      case 'GALLE':
        return const LatLng(6.0535, 80.2210);

      case 'KURUNEGALA':
        return const LatLng(7.4863, 80.3647);

      case 'MATARA':
        return const LatLng(5.9549, 80.5353);

      case 'NEGAMBO':
        return const LatLng(7.2084, 79.8362);

      case 'MATHUGAMA':
        return const LatLng(6.5222, 80.1136);

      case 'KANDY':
      default:
        return const LatLng(7.2906, 80.6337);
    }
  }

  Widget _buildStatusBadge(
    String text,
    Color color, {
    VoidCallback? onTap,
    Widget? customChild,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140, // <--- THIS FORCES IT TO BE WIDE
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        alignment: Alignment.center, // <--- THIS KEEPS TEXT IN THE MIDDLE
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color, width: 1.5),
        ),
        child:
            customChild ??
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
      ),
    );
  }

  Color _getCrowdColor() {
    if (_crowdLevel == "High") return Colors.red;

    if (_crowdLevel == "Medium") return Colors.orange;

    if (_crowdLevel == "Unknown") return Colors.grey;

    return Colors.green;
  }

  Color _getBusStatusColor() {
    if (_busStatus == "On Time") return Colors.green;

    if (_busStatus == "Delayed") return Colors.orange;

    if (_busStatus == "Departed") return Colors.blue;

    if (_busStatus == "Cancelled") return Colors.red;

    return Colors.grey;
  }

  // Helper to determine payment badge color based on pass type

  Color _getPaymentStatusColor() {
    if (_paymentStatus == 'Monthly Pass') return Colors.green;

    if (_paymentStatus == 'Single Trip') return Colors.blue;

    return Colors.red; // Pending
  }

  @override
  Widget build(BuildContext context) {
    LatLng currentBusLocation = (_busLat != null && _busLng != null)
        ? LatLng(_busLat!, _busLng!)
        : _getCityCenterFallback(widget.cityName);

    return Scaffold(
      body: Container(
        width: double.infinity,

        height: double.infinity,

        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Color(0xFFEEF9F1), Color(0xFFDFF3E6)],

            begin: Alignment.topCenter,

            end: Alignment.bottomCenter,
          ),
        ),

        child: Column(
          children: [
            ClipPath(
              clipper: WavyHeaderClipper(),

              child: Container(
                height: 180,

                width: double.infinity,

                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1B5E20), Color(0xFF4CAF50)],

                    begin: Alignment.bottomLeft,

                    end: Alignment.topRight,
                  ),
                ),

                child: Padding(
                  padding: const EdgeInsets.only(top: 70.0, left: 20.0),

                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios,

                          color: Colors.white,
                        ),

                        onPressed: () => Navigator.pop(context),
                      ),

                      Padding(
                        padding: const EdgeInsets.only(top: 4.0),

                        child: Text(
                          widget.cityName.toUpperCase(),

                          style: const TextStyle(
                            color: Colors.white,

                            fontSize: 28,

                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF1B5E20),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),

                            decoration: BoxDecoration(
                              color: Colors.white,

                              borderRadius: BorderRadius.circular(20),

                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.12),
                                  blurRadius: 6,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),

                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                const Text(
                                  "DAILY SCHEDULE",

                                  style: TextStyle(
                                    color: Colors.grey,

                                    fontSize: 15,

                                    fontWeight: FontWeight.bold,

                                    letterSpacing: 1.2,
                                  ),
                                ),

                                const SizedBox(height: 15),

                                Row(
                                  mainAxisAlignment: MainAxisAlignment.start,

                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,

                                      children: [
                                        Row(
                                          children: const [
                                            Icon(
                                              Icons.access_time,

                                              size: 16,

                                              color: Color(0xFF1B5E20),
                                            ),

                                            SizedBox(width: 5),

                                            Text(
                                              "Morning Trip",

                                              style: TextStyle(
                                                fontSize: 14,

                                                color: Colors.black87,
                                              ),
                                            ),
                                          ],
                                        ),

                                        const SizedBox(height: 2),

                                        Text(
                                          _morningTime,

                                          style: const TextStyle(
                                            fontSize: 16,

                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),

                                        const SizedBox(height: 4),

                                        Row(
                                          children: const [
                                            Icon(
                                              Icons.route,

                                              size: 16,

                                              color: Colors.grey,
                                            ),

                                            SizedBox(width: 5),

                                            Text(
                                              "Route A",

                                              style: TextStyle(fontSize: 14),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),

                                    const SizedBox(width: 70),

                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,

                                      children: [
                                        Row(
                                          children: const [
                                            Icon(
                                              Icons.access_time_filled,

                                              size: 16,

                                              color: Color(0xFF1B5E20),
                                            ),

                                            SizedBox(width: 5),

                                            Text(
                                              "Evening Trip",

                                              style: TextStyle(
                                                fontSize: 14,

                                                color: Colors.black87,
                                              ),
                                            ),
                                          ],
                                        ),

                                        const SizedBox(height: 2),

                                        Text(
                                          _eveningTime,

                                          style: const TextStyle(
                                            fontSize: 16,

                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),

                                        const SizedBox(height: 4),

                                        Row(
                                          children: const [
                                            Icon(
                                              Icons.route,

                                              size: 16,

                                              color: Colors.grey,
                                            ),

                                            SizedBox(width: 5),

                                            Text(
                                              "Route B",

                                              style: TextStyle(fontSize: 14),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),

                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 15.0),

                                  child: Divider(),
                                ),

                                const Text(
                                  "BUS STATUS",

                                  style: TextStyle(
                                    color: Colors.grey,

                                    fontSize: 15,

                                    fontWeight: FontWeight.bold,

                                    letterSpacing: 1.2,
                                  ),
                                ),

                                const SizedBox(height: 10),

                                Row(
                                  children: [
                                    const Icon(
                                      Icons.directions_bus,

                                      color: Color(0xFF1B5E20),
                                    ),

                                    const SizedBox(width: 10),

                                    const Text(
                                      "Current Status:",

                                      style: TextStyle(
                                        fontSize: 16,

                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),

                                    const Spacer(),

                                    _buildStatusBadge(
                                      _busStatus,

                                      _getBusStatusColor(),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 25),

                          const Text(
                            "  Live Route",

                            style: TextStyle(
                              color: Colors.black,

                              fontSize: 18,

                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Container(
                            height: 500,

                            width: double.infinity,

                            decoration: BoxDecoration(
                              color: Colors.white,

                              border: Border.all(
                                color: const Color(0xFF4CAF50),

                                width: 1.5,
                              ),

                              borderRadius: BorderRadius.circular(20),

                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.12),
                                  blurRadius: 6,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),

                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),

                              child: GoogleMap(
                                initialCameraPosition: CameraPosition(
                                  target: currentBusLocation,

                                  zoom: 14.0,
                                ),

                                markers: {
                                  Marker(
                                    markerId: const MarkerId('bus_loc'),

                                    position: currentBusLocation,

                                    infoWindow: const InfoWindow(
                                      title: 'Live Bus Location',
                                    ),

                                    icon: BitmapDescriptor.defaultMarkerWithHue(
                                      BitmapDescriptor.hueRed,
                                    ),
                                  ),
                                },
                              ),
                            ),
                          ),

                          const SizedBox(height: 25),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,

                              vertical: 15,
                            ),

                            decoration: BoxDecoration(
                              color: Colors.white,

                              borderRadius: BorderRadius.circular(20),

                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.12),
                                  blurRadius: 6,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),

                            child: Row(
                              children: [
                                const Icon(
                                  Icons.people_alt,

                                  color: Color(0xFF1B5E20),
                                ),

                                const SizedBox(width: 10),

                                const Text(
                                  "Crowd Level",

                                  style: TextStyle(
                                    fontSize: 16,

                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const Spacer(),

                                _buildStatusBadge(
                                  _crowdLevel,

                                  _getCrowdColor(),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 15),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,

                              vertical: 15,
                            ),

                            decoration: BoxDecoration(
                              color: Colors.white,

                              borderRadius: BorderRadius.circular(20),

                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.12),
                                  blurRadius: 6,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),

                            child: Row(
                              children: [
                                const Icon(
                                  Icons.credit_card,

                                  color: Color(0xFF1B5E20),
                                ),

                                const SizedBox(width: 10),

                                const Text(
                                  "Payment Status",

                                  style: TextStyle(
                                    fontSize: 16,

                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const Spacer(),

                                _buildStatusBadge(
                                  _paymentStatus,

                                  _getPaymentStatusColor(),

                                  onTap: _paymentStatus == 'Pending'
                                      ? _showPaymentDialog
                                      : null,

                                  customChild: _isPaymentLoading
                                      ? const SizedBox(
                                          height: 16,

                                          width: 16,

                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,

                                            color: Colors.red,
                                          ),
                                        )
                                      : null,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 30),

                          Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,

                              children: [
                                const Icon(
                                  Icons.phone,

                                  size: 16,

                                  color: Colors.grey,
                                ),

                                const SizedBox(width: 8),

                                Text(
                                  "Contact Helpline: $_contactNo",

                                  style: const TextStyle(
                                    fontSize: 14,

                                    fontWeight: FontWeight.w500,

                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 14. NEW PAGE: ABOUT US
// ==========================================
class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Color(0xFFEEF9F1), Color(0xFFDFF3E6)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            ClipPath(
              clipper: WavyHeaderClipper(),
              child: Container(
                height: 200,
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1B5E20), Color(0xFF4CAF50)],
                    begin: Alignment.bottomLeft,
                    end: Alignment.topRight,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: 80.0, left: 20.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios,
                          color: Colors.white,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(top: 4.0),
                        child: Text(
                          "ABOUT US",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(30.0),
                child: Column(
                  children: [
                    Container(
                      height: 120,
                      width: 120,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                        image: const DecorationImage(
                          image: AssetImage('assets/aboutus.jpg'),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      "Your University Shuttle Service team. We're dedicated to providing reliable, safe, and efficient commuting. Contact us for any inquiries or suggestions.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFF1B5E20),
                        fontWeight: FontWeight.w500,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 40),

                    // NEW: CONTACT INFORMATION HEADER
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Contact Information",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1B5E20),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),

                    // NEW: PHONE CARD
                    _buildContactCard(Icons.phone, "Phone", "0775915074"),
                    const SizedBox(height: 15),

                    // NEW: EMAIL CARD
                    _buildContactCard(
                      Icons.email,
                      "Email",
                      "shuttlex.app@gmail.com",
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // HELPER METHOD FOR ABOUT US CONTACT CARDS
  Widget _buildContactCard(IconData icon, String title, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF1B5E20).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color(0xFF1B5E20)),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
