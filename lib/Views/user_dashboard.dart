import 'package:flutter/material.dart';
import 'package:publicpolicyfix/Views/home_screen.dart';
import 'package:publicpolicyfix/Views/sub_optimal_policy.dart';
import 'package:publicpolicyfix/Views/policies_screen.dart';
import 'package:publicpolicyfix/Views/submit_policy_screen.dart';
import 'package:publicpolicyfix/Views/user_profile.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../Utils/localstorage.dart';
import '../Utils/routers.dart';
import '../l10n/app_localizations.dart';

class UserDashboard extends StatefulWidget {
  const UserDashboard({super.key});

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {

  int _currentIndex = 0;

  final List<Widget> _tabs = [
    const HomeScreen(),
    const PoliciesListScreen(),
    const SubmitPolicyScreen(),
    const SuboptimalPolicyScreen(),
    const UserProfile(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F2137), // Deep Navy Background
      body: SafeArea(
        child: IndexedStack(
          index: _currentIndex,
          children: _tabs,
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF162C46), // Slightly lighter navy panel
          border: Border(top: BorderSide(color: Color(0xFF1E3A5B), width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          backgroundColor: Colors.transparent,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xFFF39C12), // Warm Gold
          unselectedItemColor: Colors.blueGrey ?? Colors.grey,
          selectedFontSize: 11,
          unselectedFontSize: 11,
          elevation: 0,
          items: [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: AppLocalizations.of(context)!.home,
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.folder_open_outlined),
              activeIcon: Icon(Icons.folder),
              label: AppLocalizations.of(context)!.my_fixes,
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.add_circle_outline),
              activeIcon: Icon(Icons.add_circle),
              label: AppLocalizations.of(context)!.share_fix,
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.balance_outlined),
              activeIcon: Icon(Icons.balance_rounded),
              label: AppLocalizations.of(context)!.sub_optimal,
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: AppLocalizations.of(context)!.profile,
            ),
          ],
        ),
      ),
    );
  }

  void showLogOutPopup(index) {
    showDialog(
      context: context,
      builder: (ctx) =>
          AlertDialog(shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(30))),
            backgroundColor: Colors.black87,
            actions: <Widget>[SizedBox(height: 3.h,),
              Center(child: Icon(Icons.warning_amber,
                color: Colors.yellow, size: 35.sp,)),
              SizedBox(height: 5.h,),
              Center(
                child: Text(AppLocalizations.of(context)!.do_you_want_to,
                  style: TextStyle(
                      fontSize: 16.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.bold
                  ),
                ),
              ),
              SizedBox(height: 2.h,),
              Center(
                child: Text(AppLocalizations.of(context)!.logout,
                  style: TextStyle(
                      fontSize: 16.sp, color: Colors.white,
                      fontWeight: FontWeight.bold
                  ),
                ),
              ),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            alignment: Alignment.center,
                            height: 40,
                            width: 80,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: Colors.indigo[500]),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(AppLocalizations.of(context)!.no, style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),),
                            ),
                          ),
                        ],
                      )),
                  TextButton(
                    onPressed: () {
                      signOut(context);
                    },
                    child:
                    Container(
                      alignment: Alignment.center,
                      height: 40,
                      width: 80,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: Colors.red),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(AppLocalizations.of(context)!.yes,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold),),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10,),

            ],
          ),
    );
  }

  void signOut(BuildContext context) async {
    LocalStorage().delete("token");
    LocalStorage().delete("userData");
    LocalStorage().delete("idKey");

    Routers.replaceAllWithName(context, '/login_page');

  }
}
