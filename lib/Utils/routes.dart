
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:publicpolicyfix/Views/onboarding_screen.dart';
import 'package:publicpolicyfix/Views/submit_policy_screen.dart';

import '../AuthManagers/login.dart';
import '../Views/splash_screen.dart';

Route<dynamic> generateRoute(RouteSettings settings) {
  switch (settings.name) {

    case '/onboardingScreen':
      return MaterialPageRoute(builder: (_) =>  OnboardingScreen());
    case '/splash_screen':
      return MaterialPageRoute(builder: (_) => const SplashScreen());
    case '/user_dashboard':
      return MaterialPageRoute(builder: (_) => const SplashScreen());
    case '/login_page':
      return MaterialPageRoute(builder: (_) => const LoginScreen());
    case '/submit_policy_screen':
      return MaterialPageRoute(builder: (_) => const SubmitPolicyScreen());

    default:
    return MaterialPageRoute(builder: (_) => Container());
  }
}