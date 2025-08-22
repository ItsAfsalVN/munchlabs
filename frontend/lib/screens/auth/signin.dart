import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:munchlabs/components/button.dart';
import 'package:munchlabs/components/input_field.dart';
import 'package:munchlabs/screens/auth/signup.dart';
import 'package:http/http.dart' as http;
import 'package:munchlabs/screens/tabs/dashboard.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignIn extends StatefulWidget {
  const SignIn({super.key});

  @override
  State<SignIn> createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  final _formkey = GlobalKey<FormState>();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  Future<void> _submitForm() async {
    if (_formkey.currentState!.validate()) {
      final url = Uri.parse('http://localhost:3000/api/users/login');

      try {
        final response = await http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            "email": _emailController.text,
            "password": _passwordController.text,
          }),
        );
        final data = jsonDecode(response.body);
        if (response.statusCode == 200) {
          final token = data['token'];
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('token', token);
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data['message']))
          );

          // Use pushReplacement to prevent going back to login
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => Dashboard())
          );
        } else {
          final errorMsg = data['message'] ?? 'Login failed';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error: $errorMsg"))
          );
        }
      } catch (error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Network error: $error"))
        );
      }
    }
  }

  // Fix: Make this method properly async
  Future<void> _checkExistingToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    
    if (token != null && token.isNotEmpty) {
      // Optional: Verify token with backend before auto-login
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => Dashboard())
      );
    }
  }

  @override
  void initState() {
    super.initState();
    // Fix: Call the async method properly
    _checkExistingToken();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/background.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Padding(
            // Fix: Use EdgeInsets instead of EdgeInsetsGeometry
            padding: EdgeInsets.symmetric(horizontal: 40, vertical: 60),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Center(child: Image.asset('assets/images/logo.png')),
                Form(
                  key: _formkey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 24,
                    children: [
                      Text(
                        'Sign in',
                        style: TextStyle(
                          color: Color(0xffDCB754),
                          fontWeight: FontWeight.bold,
                          fontSize: 40,
                        ),
                      ),
                      Column(
                        spacing: 24,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InputField(
                            label: 'Email',
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Email is required";
                              }
                              if (!RegExp(
                                r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                              ).hasMatch(value)) {
                                return "Enter a valid email";
                              }
                              return null;
                            },
                          ),
                          InputField(
                            label: 'Password',
                            obscureText: true,
                            controller: _passwordController,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _submitForm(), // Submit on enter
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Password is required";
                              }
                              // Simplified validation for login (you might want less strict validation for login)
                              if (value.length < 6) {
                                return "Password too short";
                              }
                              return null;
                            },
                          ),
                          GestureDetector(
                            onTap: () {
                              // TODO: Navigate to forgot password screen
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Forgot password feature coming soon"))
                              );
                            },
                            child: Text(
                              'Forgot password?',
                              style: TextStyle(
                                color: Colors.white70,
                                decoration: TextDecoration.underline,
                                decorationColor: colors.tertiary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  spacing: 8,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Button(label: "Sign in", onPressed: _submitForm),
                    // Fix: Remove redundant GestureDetector wrapper
                    Row(
                      spacing: 8,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          "Don't have an account?",
                          style: TextStyle(color: Colors.white70),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => SignUp()),
                          ),
                          child: Text(
                            'Create one',
                            style: TextStyle(color: colors.tertiary),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}