import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:publicpolicyfix/AuthManagers/sign_up.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../Utils/localstorage.dart';
import '../Utils/routers.dart';
import '../l10n/app_localizations.dart';
import 'auth_repo.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  var errorMsg;

  var errorMessage;
  bool _hasInternet = true;
  bool _passwordVisible =false;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: willPopControll,
      child: Scaffold(
        backgroundColor: const Color(0xFF0F2137),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Logo or Brand Header
                    Center(
                      child: Container(
                        height: 70,
                        width: 70,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF39C12).withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.policy_rounded,
                          size: 36,
                          color: Color(0xFFF39C12), // Warm Gold Accent
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      AppLocalizations.of(context)!.welcome_label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                     Text(
                      AppLocalizations.of(context)!.sign_in_cont,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 36),

                    // Email Field
                    TextFormField(
                      controller: _emailController,
                      style: const TextStyle(color: Colors.white),
                      keyboardType: TextInputType.emailAddress,
                      decoration: _inputDecoration("Email Address", Icons.email_outlined),
                      validator: (value) => value!.isEmpty ? AppLocalizations.of(context)!.sign_in_cont : null,
                    ),
                    const SizedBox(height: 16),

                    // Password Field
                    TextFormField(
                      controller: _passwordController,
                      style: const TextStyle(color: Colors.white),
                      obscureText: !_passwordVisible,
                      decoration: _inputDecoration("Password", Icons.lock_outline).copyWith(
                        suffixIcon: IconButton(icon: Icon(_passwordVisible ? Icons.visibility
                            : Icons.visibility_off), color: Colors.white60,
                          onPressed: () {
                            setState(() {
                              _passwordVisible = !_passwordVisible;
                            });
                          },),
                        prefixIcon: const Icon(
                          Icons.lock,
                          color: Colors.white60,
                          size: 20,
                        ),
                      ),
                      validator: (value) => value!.isEmpty ? AppLocalizations.of(context)!.enter_pass : null,
                    ),
                    const SizedBox(height: 24),

                    // Login Button
                    ElevatedButton(
                      onPressed: _isLoading ? null : _handleLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF39C12), // Warm Gold
                        foregroundColor: const Color(0xFF0F2137),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                          : const Text(
                        "Sign In",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Navigate to Signup
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(AppLocalizations.of(context)!.dont_have_acc,
                            style: TextStyle(color: Colors.white70)),
                        SizedBox(width: 1.w,),
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const SignupScreen()),
                          ),
                          child: Text(
                            AppLocalizations.of(context)!.register,
                            style: TextStyle(
                              color: Color(0xFFF39C12),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        )
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white60),
      prefixIcon: Icon(icon, color: Colors.white60),
      filled: true,
      fillColor: Colors.white.withOpacity(0.05),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFF39C12), width: 1.5),
      ),
    );
  }

  void _handleLogin() {
    if (_formKey.currentState!.validate()) {
      signin();
    }
  }

  void signin() async {
    setState(() {
      _isLoading = true;
      errorMessage = "";
    });
    final AuthRepo authRepo = AuthRepo();
    try {
      Response? response = await authRepo.login({
        "email": _emailController.text,
        "password": _passwordController.text
      });

      if (response != null && response.statusCode == 200) {
        var userData = response.data;

        await LocalStorage().store("userData", userData["user"]);
        await LocalStorage().store("token", userData["access_token"]);
        await LocalStorage().store("idKey", userData["user"]["id"]);

        await _signInToFirebase(userData["firebase_token"], userData["user"]);

        if (!mounted) return;
        Routers.replaceAllWithName(context, '/user_dashboard');
        return;
      }
      if (response != null) {
        String msg =
            response.data["message"] ?? "Login failed. Please try again.";
        setState(() {
          errorMessage = msg;
        });
      } else {
        displayServerError();
      }
    } catch (e, str) {
      debugPrint("Error: $e");
      debugPrint("StackTrace: $str");
      displayServerError();
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> stopLoader() async {
    Navigator.of(context).pop();
  }

  Future<void> checkInternetConnection() async {
    final List<ConnectivityResult> connectivityResult = await (Connectivity().checkConnectivity());

    if ((connectivityResult.contains(ConnectivityResult.none))) {
      setState(() {
        _hasInternet = false;
      });
    } else {
      setState(() {
        _hasInternet = true;
      });
    }
  }

  Future<bool> willPopControll() async {
    return (await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(AppLocalizations.of(context)!.exit_app),
        actions: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('No'),
              ),
              TextButton(
                onPressed: () => exitApp(),
                child: const Text('Yes'),
              ),
            ],
          ),
        ],
      ),
    )) ??
        false;
  }

  exitApp() {
    Future.delayed(const Duration(milliseconds: 1000), () {
      SystemChannels.platform.invokeMethod('SystemNavigator.pop');
    });
  }

  Widget buildNoInternetPopup() {
    return Center(
      child: SizedBox(
        height: 23.h,
        child: Dialog(
          backgroundColor: Colors.grey,
          child: Column(
            children: [
              SizedBox(height: 2.h),
              Center(
                child: Text(
                  AppLocalizations.of(context)!.no_internet_access,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              SizedBox(height: 1.h),
              Center(
                child: Text(
                  AppLocalizations.of(context)!.reconnect,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Exit (Android) or Cancel (iOS)
                  TextButton(
                    onPressed: () {
                      if (Platform.isAndroid) {
                        exitApp();
                      } else {
                        Navigator.pop(context); // Cancel: just close dialog
                      }
                    },
                    child: Container(
                      alignment: Alignment.center,
                      height: 5.h,
                      width: 20.w,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: Colors.red),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          Platform.isAndroid
                              ? AppLocalizations.of(context)!.exit_lbl
                              : "Cancel", // Fallback or localized cancel
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),

                  // Reload button
                  TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/splash_screen');
                    },
                    child: Container(
                      alignment: Alignment.center,
                      height: 5.h,
                      width: 20.w,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: Colors.green),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          AppLocalizations.of(context)!.reload_lbl,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  void displayServerError() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.black,
        duration: const Duration(seconds: 3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: Text(
          errorMessage,
          style: TextStyle(color: Colors.white, fontSize: 14.sp),
        ),
      ),
    );
  }

  Future<void> _signInToFirebase(String? firebaseToken, Map<String, dynamic>? userMap) async {
    if (firebaseToken == null || firebaseToken.isEmpty) return;

    try {
      final userCredential =
      await FirebaseAuth.instance.signInWithCustomToken(firebaseToken);
      debugPrint("Firebase Auth Success! UID: ${userCredential.user?.uid}");
    } on FirebaseAuthException catch (e) {
      debugPrint("Firebase Auth Error (${e.code}): ${e.message}");
    } catch (e) {
      debugPrint("Unexpected Firebase Sign-In Error: $e");
    }
  }
}