
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eztrak_training_platform/pages/auth/sign_up_screen.dart';

import '../../../constants.dart';
import '../../../theme/color.dart';
import '../../../widgets/clayButton.dart';
import '../../dashbord.dart';
import '../forgot_password_screen.dart';

class SignInForm extends StatefulWidget {
  const SignInForm({super.key});

  @override
  State<SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends State<SignInForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscureText = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleSignIn() async {
    // if (kDebugMode) {
      _emailController.text = "abc@gmail.com";
      _passwordController.text = "Aabc@gmail.com1234";
    // }

    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      // Check if widget is still mounted before updating state
      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        // Navigate to main app
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const DashbordPage()),
          (Route<dynamic> route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Logo and Title
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: primary, width: 3),
              ),
              margin: const EdgeInsets.only(right: 8),
            ),
            Text(
              "Struct Surgen",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 22,
                color: darker,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          "Welcome Back!",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            color: mainTextColor,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "Hello there, sign in to continue!",
          textAlign: TextAlign.center,
          style: TextStyle(
            color: inActiveColor.withOpacity(0.8),
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 28),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Email Label
              Text(
                "Email Address",
                style: TextStyle(
                  color: primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _emailController,
                validator: (value) => emailValidator(value),
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  prefixIcon: Container(
                    margin: const EdgeInsets.all(12),
                    child: SvgPicture.asset(
                      'assets/icons/profile.svg',
                      width: 20,
                      height: 20,
                      colorFilter: ColorFilter.mode(
                        inActiveColor.withOpacity(0.7),
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                  hintText: "abc@gmail.com",
                  hintStyle: TextStyle(
                    color: inActiveColor.withOpacity(0.7),
                    fontSize: 16,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide:
                        BorderSide(color: primary.withOpacity(0.3), width: 1.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: primary, width: 2),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Colors.red, width: 1.5),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Colors.red, width: 2),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                ),
              ),
              const SizedBox(height: 18),
              // Password Label
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Password",
                    style: TextStyle(
                      color: mainTextColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ForgotPasswordScreen(),
                      ),
                    ),
                    child: Text(
                      "Forgot?",
                      style: TextStyle(
                        color: primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _passwordController,
                obscureText: _obscureText,
                validator: (value) => passwordValidator(value),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  prefixIcon: Container(
                    margin: const EdgeInsets.all(12),
                    child: SvgPicture.asset(
                      'assets/icons/lock.svg',
                      width: 20,
                      height: 20,
                      colorFilter: ColorFilter.mode(
                        inActiveColor.withOpacity(0.7),
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                  suffixIcon: GestureDetector(
                    onTap: () {
                      setState(() {
                        _obscureText = !_obscureText;
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.all(12),
                      child: SvgPicture.asset(
                        _obscureText
                            ? 'assets/icons/invisible.svg'
                            : 'assets/icons/visible.svg',
                        width: 20,
                        height: 20,
                        colorFilter: ColorFilter.mode(
                          inActiveColor.withOpacity(0.7),
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                  hintText: "••••••••",
                  hintStyle: TextStyle(
                    color: inActiveColor.withOpacity(0.7),
                    fontSize: 16,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide:
                        BorderSide(color: primary.withOpacity(0.3), width: 1.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: primary, width: 2),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Colors.red, width: 1.5),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Colors.red, width: 2),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                ),
              ),
              const SizedBox(height: 28),
              // Login Button
              ClayButton(
                text:  _isLoading ? "Loading..." : "Login",
                width: MediaQuery.of(context).size.width / 2,
                height: 60,

                onTap: () {
                  if(!_isLoading){
                    _handleSignIn();
                  }

                },
              ),
              // SizedBox(
              //   height: 56,
              //   child: ElevatedButton(
              //     onPressed: _isLoading ? null : _handleSignIn,
              //     style: ElevatedButton.styleFrom(
              //       backgroundColor: primary,
              //       foregroundColor: Colors.white,
              //       shape: RoundedRectangleBorder(
              //         borderRadius: BorderRadius.circular(16),
              //       ),
              //       textStyle: const TextStyle(
              //         fontSize: 18,
              //         fontWeight: FontWeight.bold,
              //       ),
              //     ),
              //     child: _isLoading
              //         ? const SizedBox(
              //             width: 24,
              //             height: 24,
              //             child: CircularProgressIndicator(
              //               color: Colors.white,
              //               strokeWidth: 2,
              //             ),
              //           )
              //         : const Text("Login"),
              //   ),
              // ),
               SizedBox(height: 24),
              // Sign Up Link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Don't have an account? ",
                    style: TextStyle(
                      color: inActiveColor.withOpacity(0.7),
                      fontSize: 14,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const SignUpScreen()),
                      );
                    },
                    child: Text(
                      "Sign Up",
                      style: TextStyle(
                        color: primary,
                        fontSize: 14,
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
    );
  }
}
