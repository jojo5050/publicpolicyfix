import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'AuthManagers/language_provider.dart';
import 'Models/global_variables.dart';
import 'app.dart';
import 'firebase_options.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  await loadUserID();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  var dir = await getApplicationDocumentsDirectory();
  Hive.init(dir.path);


  runApp(ChangeNotifierProvider<LanguageProvider>(
    create: (_) => LanguageProvider(preferences),
    child: const App(),
  ),);

}

Future<int?> loadUserID() async {
  final prefs = await SharedPreferences.getInstance();
  final usersID = prefs.getInt('userID');

  if (usersID != null) {
    userid = usersID;
  }
  return usersID;
}

