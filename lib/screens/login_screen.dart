import 'package:flutter/material.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import '../services/firebase_service.dart';

// Color Palette
const Color kPrimaryBlue = Color(0xFF1E4BA9);
const Color kSecondaryBlue = Color(0xFF366ED8);
const Color kLightBlueBg = Color(0xFFE6EEFA);
const Color kTextPrimary = Color(0xFF121212);
const Color kTextSecondary = Color(0xFF4D4D4D);
const double kBorderRadius = 20.0;

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  bool _isLoading = false;

  Future<void> _signInWithGoogle() async {
    setState(() => _isLoading = true);

    try {
      final userCredential = await _firebaseService.signInWithGoogle();
      
      if (userCredential != null && mounted) {
        Navigator.pushReplacementNamed(context, '/home');
      } else if (mounted) {
        showError("Google Sign In failed. Please try again.");
      }
    } catch (e) {
      if (mounted) {
        showError("An error occurred during sign in: $e");
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void showError(String message) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      title: "Oops!",
      desc: message,
      btnOkOnPress: () {},
    ).show();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kLightBlueBg,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 40),
              const Text(
                "Borrowed Items Tracker", 
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: kPrimaryBlue,
                ),
              ),
              const SizedBox(height: 20),

              Card(
                elevation: 12,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(kBorderRadius),
                ),
                shadowColor: Colors.black12,
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(30),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: kPrimaryBlue.withOpacity(0.2),
                        backgroundImage: const NetworkImage(
                            'https://cdn-icons-png.flaticon.com/512/1946/1946429.png'),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        "Welcome!",
                        style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: kPrimaryBlue),
                      ),
                      const SizedBox(height: 25),

                      // Google Sign In Button
                      ElevatedButton.icon(
                        onPressed: _isLoading ? null : _signInWithGoogle,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(kBorderRadius),
                            side: const BorderSide(color: Colors.grey),
                          ),
                          elevation: 2,
                        ),
                        icon: _isLoading 
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Image.network(
                              'https://upload.wikimedia.org/wikipedia/commons/5/53/Google_%22G%22_Logo.svg',
                              height: 24,
                            ),
                        label: Text(
                          _isLoading ? "Signing in..." : "Sign in with Google",
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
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