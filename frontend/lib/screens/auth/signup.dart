import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:munchlabs/components/button.dart';
import 'package:munchlabs/components/input_field.dart';
import 'package:munchlabs/screens/auth/signin.dart';
import 'package:http/http.dart' as http;
import 'package:munchlabs/screens/tabs/dashboard.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  final _formkey = GlobalKey<FormState>();

  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  Future<void> _submitForm() async {
    if (_formkey.currentState!.validate()) {
      final url = Uri.parse("http://localhost:3000/api/users/register");

      try {
        final response = await http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            "username": _usernameController.text,
            "email": _emailController.text,
            "password": _passwordController.text,
          }),
        );

        final data = jsonDecode(response.body);

        if (response.statusCode == 201) {
          final token = data['token'];
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('token', token);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(data['message'] ?? "Account created successfully!"),
            ),
          );

          // Use pushReplacement to prevent going back to signup
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => Dashboard()),
          );
        } else {
          final error = data['message'] ?? 'Registration failed';
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Error: $error")));
        }
      } catch (error) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Network error: $error")));
      }
    }
  }

  // Fix: Make this method properly async
  Future<void> _checkExistingToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token != null && token.isNotEmpty) {
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (context) => Dashboard()));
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
            padding: EdgeInsets.symmetric(horizontal: 40, vertical: 60),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 48,
                children: [
                  Center(child: Image.asset('assets/images/logo.png')),
                  Form(
                    key: _formkey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 24,
                      children: [
                        // Fix: Change title to "Sign up"
                        Text(
                          'Sign up',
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
                              // Fix: Capitalize label
                              label: 'Username',
                              controller: _usernameController,
                              keyboardType: TextInputType.text,
                              textInputAction: TextInputAction.next,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return "Username is required";
                                }
                                if (value.length < 3) {
                                  return "Username must be at least 3 characters";
                                }
                                if (!RegExp(
                                  r'^[a-zA-Z0-9_]+$',
                                ).hasMatch(value)) {
                                  return "Username can only contain letters, numbers, and underscores";
                                }
                                return null;
                              },
                            ),
                            InputField(
                              // Fix: Capitalize label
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
                              // Fix: Capitalize label
                              label: 'Password',
                              controller: _passwordController,
                              obscureText: true,
                              textInputAction: TextInputAction.next,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return "Password is required";
                                }
                                if (value.length < 8) {
                                  return "Password must be at least 8 characters";
                                }
                                if (!RegExp(r'(?=.*[a-z])').hasMatch(value)) {
                                  return "Password must contain at least one lowercase letter";
                                }
                                if (!RegExp(r'(?=.*[A-Z])').hasMatch(value)) {
                                  return "Password must contain at least one uppercase letter";
                                }
                                if (!RegExp(r'(?=.*\d)').hasMatch(value)) {
                                  return "Password must contain at least one digit";
                                }
                                if (!RegExp(
                                  r'(?=.*[!@#\$&*~])',
                                ).hasMatch(value)) {
                                  return "Password must contain at least one special character (!@#\$&*~)";
                                }
                                return null;
                              },
                            ),
                            InputField(
                              // Fix: Capitalize label
                              label: 'Confirm Password',
                              obscureText: true,
                              controller: _confirmPasswordController,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) =>
                                  _submitForm(), // Submit on enter
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return "Please confirm your password";
                                }
                                if (value != _passwordController.text) {
                                  return "Passwords do not match";
                                }
                                return null;
                              },
                            ),
                            // Fix: Remove "Forgot password?" from signup (it doesn't make sense here)
                            // If you want terms and conditions, add it here instead:
                            /*
                            Row(
                              children: [
                                Checkbox(value: _acceptTerms, onChanged: (value) {
                                  setState(() => _acceptTerms = value ?? false);
                                }),
                                Expanded(
                                  child: Text(
                                    "I agree to the Terms and Conditions",
                                    style: TextStyle(color: Colors.white70),
                                  ),
                                ),
                              ],
                            ),
                            */
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    spacing: 8,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Button(label: "Sign up", onPressed: _submitForm),
                      // Fix: Remove redundant GestureDetector wrapper
                      Row(
                        spacing: 8,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            "Already have an account?",
                            style: TextStyle(color: Colors.white70),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (context) => SignIn()),
                            ),
                            child: Text(
                              'Sign in',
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
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}
