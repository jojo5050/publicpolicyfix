import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:publicpolicyfix/Utils/routers.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../AuthManagers/language_provider.dart';
import '../l10n/app_localizations.dart';

class SelectLanguage extends StatefulWidget {
  const SelectLanguage({Key? key}) : super(key: key);

  @override
  State<SelectLanguage> createState() => _SelectLanguageState();
}

class _SelectLanguageState extends State<SelectLanguage> {

  final Map<String, Map<String, String>> languageNames = {
    'en': {'name': 'English', 'native': 'English'},
    'fr': {'name': 'French', 'native': 'Français'},
    'ar': {'name': 'Arabic', 'native': 'العربية'},
    'sw': {'name': 'Swahili', 'native': 'Kiswahili'},
  };

  final List<Locale> availableLanguages = [
    const Locale('en', 'US'),
    const Locale('fr', 'FR'),
    const Locale('ar', 'AR'),
    const Locale('sw', 'SW'),
  ];

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final currentLocale = Localizations.localeOf(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0F2137),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF0F2137),
        centerTitle: true,
        title: Text(
          AppLocalizations.of(context)!.select_lang,
          style: TextStyle(
            color: Colors.white,
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        itemCount: availableLanguages.length,
        itemBuilder: (context, index) {
          final locale = availableLanguages[index];
          final langData = languageNames[locale.languageCode] ?? {};
          final languageName = langData['name'] ?? '';
          final nativeName = langData['native'] ?? '';
          final isSelected = currentLocale.languageCode == locale.languageCode;

          return Container(
            margin: EdgeInsets.only(bottom: 1.5.h),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(14.sp),
                onTap: () {
                  _showConfirmationDialog(context, languageProvider, locale, languageName);
                },
                child: Ink(
                  decoration: BoxDecoration(
                    color: const Color(0xFF162C46), // Matches your app's dark container style
                    borderRadius: BorderRadius.circular(14.sp),
                    border: Border.all(
                      color: isSelected ? const Color(0xFFF39C12) : Colors.white.withOpacity(0.1),
                      width: isSelected ? 1.5 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(2.5.w),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFFF39C12).withOpacity(0.15)
                                : Colors.white.withOpacity(0.05),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.language,
                            color: isSelected ? const Color(0xFFF39C12) : Colors.white70,
                            size: 20.sp,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                languageName,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 0.4.h),
                              Text(
                                nativeName,
                                style: TextStyle(
                                  color: Colors.white60,
                                  fontSize: 13.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          Icon(
                            Icons.check_circle_rounded,
                            color: const Color(0xFFF39C12),
                            size: 22.sp,
                          )
                        else
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: Colors.white38,
                            size: 14.sp,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showConfirmationDialog(
      BuildContext context, LanguageProvider provider, Locale locale, String languageName) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF162C46), // Harmonized dark popup dialog
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.sp),
            side: BorderSide(color: Colors.white.withOpacity(0.1)),
          ),
          title: Text(
            "Confirm Language Change",
            style: TextStyle(
              color: Colors.white,
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Padding(
            padding: EdgeInsets.only(top: 1.h),
            child: Text(
              languageName,
              style: TextStyle(
                color: const Color(0xFFF39C12),
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          actions: [
            TextButton(
              child: Text(
                'Cancel',
                style: TextStyle(color: Colors.white60, fontSize: 14.sp),
              ),
              onPressed: () {
                Navigator.pop(dialogContext);
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF39C12),
                foregroundColor: const Color(0xFF0F2137),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.sp),
                ),
                elevation: 0,
              ),
              child: Text(
                'OK',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp),
              ),
              onPressed: () {
                provider.changeLanguage(locale);
                Navigator.pop(dialogContext);
                Routers.pushNamed(context, '/onboardingScreen');
              },
            ),
          ],
        );
      },
    );
  }


}