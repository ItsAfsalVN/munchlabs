import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:munchlabs/screens/auth/signin.dart';
import 'package:munchlabs/screens/tabs/dashboard.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _lottieController;

  // Fix: Create a separate async method for initialization
  Future<void> _initializeApp() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    // Store the token status for navigation decision
    _hasValidToken = token != null && token.isNotEmpty;

    // Optional: Verify token with backend
    // if (_hasValidToken) {
    //   _hasValidToken = await _verifyToken(token);
    // }
  }

  bool _hasValidToken = false;

  @override
  void initState() {
    super.initState();
    _lottieController = AnimationController(vsync: this);
    // Fix: Call async method properly
    _initializeApp();
  }

  @override
  void dispose() {
    _lottieController.dispose();
    super.dispose();
  }

  // Fix: Create a method to handle navigation based on token status
  void _navigateToNextScreen() {
    if (!mounted) return;

    Widget nextScreen = _hasValidToken ? const Dashboard() : const SignIn();

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => nextScreen,
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: colors.primary,
      body: Center(
        child: Lottie.asset(
          'assets/lottie/eating.json',
          controller: _lottieController,
          onLoaded: (composition) {
            _lottieController.duration = composition.duration;
            _lottieController.forward(from: 0);

            // Navigate when animation ends
            _lottieController.addStatusListener((status) {
              if (status == AnimationStatus.completed) {
                _navigateToNextScreen();
              }
            });
          },
          width: MediaQuery.of(context).size.width * 0.8,
          height: 135,
        ),
      ),
    );
  }

  // Optional: Method to verify token with backend
  /*
  Future<bool> _verifyToken(String token) async {
    try {
      final response = await http.get(
        Uri.parse('http://localhost:3000/api/users/verify'),
        headers: {'Authorization': 'Bearer $token'},
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
  */
}
