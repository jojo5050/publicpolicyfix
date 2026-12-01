import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:publicpolicyfix/Utils/loader_fading.dart';
import 'package:publicpolicyfix/Views/user_dashboard.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../AuthManagers/auth_provider.dart';
import '../Models/user.dart';
import '../Utils/localstorage.dart';
import '../l10n/app_localizations.dart';
import 'select_language.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    final data = await fetchConfirmationData(context);
    if (!mounted) return;

    final token = data["token"];

    if (token != null && token.toString().isNotEmpty) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const UserDashboard()),
      );
    } else {
      // No token, navigate to Language / Onboarding selection
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const SelectLanguage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F2137), // Institutional Navy
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // App Logo
            Image.asset(
              'assets/images/logo.png',
              width: 120,
              height: 120,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.gavel_rounded,
                size: 80,
                color: Color(0xFFF39C12),
              ),
            ),
            const SizedBox(height: 24),
             Text(
              AppLocalizations.of(context)!.africa_public_policy_fix,
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10.h),
            // Loading indicator
             SizedBox(
              width: 10.w,
              height: 5.h,
              child: LoaderFading(),
            ),
          ],
        ),
      ),
    );
  }

  Future<Map<String, dynamic>> fetchConfirmationData(

      BuildContext context) async {

    return await Future.delayed(const Duration(seconds: 3), () async {

      String? accessToken = "";

      String uRole = "";

      bool isAuthenticated = false;

      User user = User();

      try {

        dynamic userinfo = await LocalStorage().fetch("userData");
        accessToken = await (LocalStorage().fetch("token")) ?? "";
        uRole = await (LocalStorage().fetch("roleKey")) ?? "";

        if (userinfo != null) {
          user = User.fromJson(Map<String, dynamic>.from(userinfo));
          context.read<AuthProvider>().user =
          Map<String, dynamic>.from(userinfo);

        }

      } catch (e, str) {

        debugPrint("$e");

        debugPrint("StackTrace$str");

      }

      return {"token": accessToken, "user": user, "roleKey": uRole};

    });

  }
}
