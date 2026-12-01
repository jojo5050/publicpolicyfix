import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:csc_picker_plus/csc_picker_plus.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:publicpolicyfix/AuthManagers/login.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../Models/global_variables.dart';
import '../Utils/form_validators.dart';
import '../Utils/localstorage.dart';
import '../Utils/routers.dart';
import '../l10n/app_localizations.dart';
import 'auth_repo.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> with FormValidators {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  TextEditingController confirmPassController = TextEditingController();

  bool _isLoading = false;
  bool _passwordVisible =false;
  bool _hasInternet = true;

  String? userCountryValue;
  String? userStateValue;
  String? userCityValue;

  PhoneNumber phoneNum = PhoneNumber(isoCode: "NGN");

  var errorMessage;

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
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                   Text(
                    AppLocalizations.of(context)!.create_acc,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppLocalizations.of(context)!.join_the_network,
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 24),

                  // Full Name
                  TextFormField(
                    controller: _nameController,
                    style: const TextStyle(color: Colors.white),
                    decoration: _inputDecoration(AppLocalizations.of(context)!.full_name, Icons.person_outline),
                    validator: (v) => v!.isEmpty ? AppLocalizations.of(context)!.name_required : null,
                  ),
                  const SizedBox(height: 16),

                  // Email
                  TextFormField(
                    controller: _emailController,
                    style: const TextStyle(color: Colors.white),
                    keyboardType: TextInputType.emailAddress,
                    decoration: _inputDecoration("Email Address", Icons.email_outlined),
                    validator: (v) => v!.isEmpty ? AppLocalizations.of(context)!.enter_email : null,
                  ),
                  const SizedBox(height: 16),


                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 0.5.h),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      border: Border.all(width: 1, color: Colors.white24),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: InternationalPhoneNumberInput(
                      textStyle: const TextStyle(color: Colors.white),
                      selectorTextStyle: const TextStyle(color: Colors.white),
                      inputDecoration: InputDecoration(
                        contentPadding: EdgeInsets.symmetric(vertical: 1.5.h),
                        border: InputBorder.none,
                        hintText: AppLocalizations.of(context)!.phone_num,
                        hintStyle: const TextStyle(color: Colors.white54),
                        enabledBorder: InputBorder.none,
                        errorStyle: const TextStyle(height: 1.2),
                      ),
                      textFieldController: _phoneController,
                      formatInput: true,
                      initialValue: phoneNum,
                      selectorConfig: const SelectorConfig(
                        selectorType: PhoneInputSelectorType.BOTTOM_SHEET,
                        setSelectorButtonAsPrefixIcon: true,
                        leadingPadding: 8,
                      ),
                      keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
                      onInputChanged: (PhoneNumber phoneNum) {},
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Padding(
                    padding: EdgeInsets.only(left: 8.0),
                    child: Text(
                      AppLocalizations.of(context)!.tel_num_notice,
                      style: TextStyle(
                        color: Colors.white60,
                        fontSize: 12.sp,
                      ),
                    ),
                  ),
                  SizedBox(height: 2.h),

                  Padding(
                    padding: EdgeInsets.only(left: 8.0),
                    child: Text(AppLocalizations.of(context)!.enter_location,
                      //AppLocalizations.of(context)!.tel_num_notice,
                      style: TextStyle(
                        color: Colors.white60,
                        fontSize: 12.sp,
                      ),
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: CSCPickerPlus(
                      dropdownDecoration: BoxDecoration(
                        color: const Color(0xFF0F2137),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white30),
                      ),
                      disabledDropdownDecoration: BoxDecoration(
                        color: Colors.white10,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      selectedItemStyle: const TextStyle(color: Colors.white, fontSize: 14),
                      dropdownHeadingStyle: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      dropdownItemStyle: const TextStyle(color: Colors.black, fontSize: 14), // dropdown list items readable
                    //  searchBarTextStyle: const TextStyle(color: Colors.black),
                      onCountryChanged: (value) {
                        setState(() => userCountryValue = value);
                      },
                      onStateChanged: (value) {
                        setState(() => userStateValue = value);
                      },
                      onCityChanged: (value) {
                        userCityValue = value;
                      },
                    ),
                  ),
                  SizedBox(height: 2.h),

                  // Password Field
                  TextFormField(
                    obscureText: !_passwordVisible,
                    textAlignVertical: TextAlignVertical.center,
                    cursorColor: const Color(0xFFF39C12),
                    style: TextStyle(color: Colors.white, fontSize: 16.sp),
                    controller: _passwordController,
                    validator: validatePassword,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(vertical: 16.0),
                      border: InputBorder.none,
                      enabledBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Colors.white24, width: 1),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Color(0xFFF39C12), width: 1.5),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _passwordVisible ? Icons.visibility : Icons.visibility_off,
                          color: Colors.white54,
                        ),
                        onPressed: () => setState(() => _passwordVisible = !_passwordVisible),
                      ),
                      prefixIcon: const Icon(Icons.lock_outline, color: Colors.white54, size: 20),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.05),
                      hintText: AppLocalizations.of(context)!.pass_lebel,
                      hintStyle: const TextStyle(color: Colors.white54),
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Padding(
                    padding: EdgeInsets.only(left: 8.0),
                    child: Text(
                      AppLocalizations.of(context)!.minimum_pass,
                      style: TextStyle(color: Colors.white60, fontSize: 12.sp),
                    ),
                  ),
                  SizedBox(height: 2.h),

                  // Confirm Password Field
                  TextFormField(
                    obscureText: !_passwordVisible,
                    textAlignVertical: TextAlignVertical.center,
                    cursorColor: const Color(0xFFF39C12),
                    style: TextStyle(color: Colors.white, fontSize: 16.sp),
                    controller: confirmPassController,
                    validator: confirmPassValidator,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(vertical: 16.0),
                      border: InputBorder.none,
                      enabledBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Colors.white24, width: 1),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Color(0xFFF39C12), width: 1.5),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _passwordVisible ? Icons.visibility : Icons.visibility_off,
                          color: Colors.white54,
                        ),
                        onPressed: () => setState(() => _passwordVisible = !_passwordVisible),
                      ),
                      prefixIcon: const Icon(Icons.lock_outline, color: Colors.white54, size: 20),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.05),
                      hintText: AppLocalizations.of(context)!.confirm_pass_label,
                      hintStyle: const TextStyle(color: Colors.white54),
                    ),
                  ),

                  SizedBox(height: 5.h),

                  // Register Button
                  ElevatedButton(
                    onPressed: _isLoading ? null : _handleRegister,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF39C12),
                      foregroundColor: const Color(0xFF0F2137),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                        : Text(AppLocalizations.of(context)!.complete_registration, style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  SizedBox(height: 5.h),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(AppLocalizations.of(context)!.already_have_acc,
                          style: TextStyle(color: Colors.white70)),
                      SizedBox(width: 1.w,),
                      GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                        ),
                        child: Text(
                          AppLocalizations.of(context)!.login_here,
                          style: TextStyle(
                            color: Color(0xFFF39C12),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 5.h),
                ],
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
      prefixIcon: Icon(icon, color: Colors.white54),
      filled: true,
      fillColor: Colors.white.withOpacity(0.05),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.white24, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Color(0xFFF39C12), width: 1.5),
      ),
    );
  }

  void _handleRegister() {
    if (_formKey.currentState!.validate()) {
      register();
    }
  }

  String? confirmPassValidator(String? value) {

    if(value != _passwordController.text){
      return AppLocalizations.of(context)!.pass_did_not_match;
    }
    return null;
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
                  TextButton(
                    onPressed: () {
                      if (Platform.isAndroid) {
                        exitApp();
                      } else {
                        Navigator.pop(context);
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
                              : "Cancel",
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

  void register() async {
    setState(() {
      _isLoading = true;
      errorMessage = "";
    });
    final AuthRepo authRepo = AuthRepo();
    final countryValue = userCountryValue
        .toString()
        .replaceAll(RegExp(r'\uD83C[\uDDE6-\uDDFF]'), '')
        .trim();
    try {
      Response? response = await authRepo.register({
        "name": _nameController.text,
        "email": _emailController.text,
        "password": _passwordController.text,
        "phone_number": _phoneController.text,
        "country": countryValue,
        "state": userStateValue.toString(),
        "city": userCityValue.toString()
      });

      if (response != null && response.statusCode == 201) {
        var userdata = response.data;
        profilePic =
        "https://ui-avatars.com/api/?name=${Uri.encodeComponent(_nameController.text)}";

        await LocalStorage().store("userData", userdata["user"]);
        await LocalStorage().store("token", userdata["access_token"]);
        await LocalStorage().store("idKey", userdata["user"]["id"]);
        
        await _signInToFirebase(userdata["firebase_token"], userdata["user"]);

        desplaySignupsuccessmssg();

        if (!mounted) return;
        Routers.replaceAllWithName(context, '/user_dashboard');
        return;
      }
      if (response != null) {
        String msg =
            response.data["message"] ?? "Registration failed. Please try again.";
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

  Future desplaySignupsuccessmssg() async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.black,
        duration: const Duration(seconds: 3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: Text(
          AppLocalizations.of(context)!.reg_success_msp,
          style: TextStyle(color: Colors.yellow, fontSize: 14.sp),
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
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
      ),
    );
  }


  Future<void> _signInToFirebase(
      String? firebaseToken,
      Map<String, dynamic>? userMap,
      ) async {
    if (firebaseToken == null || firebaseToken.isEmpty) return;

    try {
      final userCredential =
      await FirebaseAuth.instance.signInWithCustomToken(firebaseToken);
      final uid = userCredential.user?.uid;
      debugPrint("Firebase Auth Success! UID: $uid");

      if (uid != null && userMap != null) {
        await FirebaseFirestore.instance.collection('users').doc(uid).set({
          'uid': uid,
          'name': userMap['name'] ?? '',
          'email': userMap['email'] ?? '',
          'country': userMap['country'] ?? '',
          'state': userMap['state'] ?? '',
          'city': userMap['city'] ?? '',
          'last_seen': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        debugPrint(" User synced to Firestore users/$uid");
      }
    } on FirebaseAuthException catch (e) {
      debugPrint("Firebase Auth Error (${e.code}): ${e.message}");
    } catch (e) {
      debugPrint("Firestore Sync Error: $e");
    }
  }
}