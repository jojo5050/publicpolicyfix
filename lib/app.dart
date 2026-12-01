import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import 'AuthManagers/auth_provider.dart';
import 'AuthManagers/language_provider.dart';
import 'Utils/connectinity_wrapper.dart';
import 'Utils/routes.dart';
import 'Views/splash_screen.dart';
import 'l10n/app_localizations.dart';
import 'main.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class App extends StatefulWidget {
  const App({Key? key}) : super(key: key);

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> with WidgetsBindingObserver {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }


  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final locale = languageProvider.locale;
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
            create: (_) => AuthProvider()
        ),

      ],
      child: MaterialApp(
        navigatorKey: navigatorKey,
        title: "Africa Public Policy Fix",
        theme: ThemeData(
          useMaterial3: false,
          fontFamily: 'Interfont',
          colorScheme: ColorScheme.fromSwatch().copyWith(
            primary: Colors.blueAccent,
            //  primary: AppColors.primary
          ),
        ),
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale("en"),
          Locale("fr"),
          Locale("ar"),
          Locale("sw")
        ],
        builder: (context, child) {
          return ConnectivityWrapper(
            child: ResponsiveSizer(
              builder: (context, orientation, screenType) {
                return child ?? const SizedBox();
              },
            ),
          );
        },
        home: const SplashScreen(),
        onGenerateRoute: generateRoute,
      ),
    );
  }

}