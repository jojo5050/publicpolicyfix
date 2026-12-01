
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';

import '../AuthManagers/auth_provider.dart';
import 'localstorage.dart';

class NavigationService {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  Future<dynamic> navigateTo(String routeName) {
    return navigatorKey.currentState!.pushNamed(routeName);
  }


  Future<dynamic> logOut() async {
    LocalStorage appLocalStorage = LocalStorage();
    AuthProvider authProvider = Provider.of<AuthProvider>(navigatorKey.currentContext!, listen: false);

    authProvider.token = "";
    await appLocalStorage.store("access_token", "");

    return navigatorKey.currentState!.pushNamedAndRemoveUntil("/signin", (Route r) => r == null);
  }

  goBack() {
    return navigatorKey.currentState!.pop();
  }


  BuildContext? getAppContext() {
    return navigatorKey.currentContext;
  }
}