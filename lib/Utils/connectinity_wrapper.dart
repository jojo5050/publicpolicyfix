import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

class ConnectivityWrapper extends StatefulWidget {
  final Widget child;
  const ConnectivityWrapper({Key? key, required this.child}) : super(key: key);

  @override
  State<ConnectivityWrapper> createState() => _ConnectivityWrapperState();
}

class _ConnectivityWrapperState extends State<ConnectivityWrapper> {
  late StreamSubscription<List<ConnectivityResult>> _subscription;
  bool _hasInternet = true;

  @override
  void initState() {
    super.initState();
    _initConnectivity();
    // Listen for real-time connection state changes
    _subscription = Connectivity().onConnectivityChanged.listen(_updateConnectionStatus);
  }

  Future<void> _initConnectivity() async {
    final results = await Connectivity().checkConnectivity();
    _updateConnectionStatus(results);
  }

  void _updateConnectionStatus(List<ConnectivityResult> results) {
    setState(() {
      _hasInternet = !results.contains(ConnectivityResult.none);
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (!_hasInternet)
          Container(
            color: Colors.black.withOpacity(0.7),
            child: Center(
              child: _buildNoInternetDialog(context),
            ),
          ),
      ],
    );
  }

  Widget _buildNoInternetDialog(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF162C46),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, color: Color(0xFFF39C12), size: 48),
            const SizedBox(height: 16),
             Text(
              AppLocalizations.of(context)!.no_internet_access,
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context)!.please_check_ur_network,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Exit (Android) or Cancel (iOS)
                TextButton(
                  onPressed: () {
                    if (Platform.isAndroid) {
                      exit(0);
                    } else {
                      Navigator.pop(context);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: Colors.pink.withOpacity(0.2),
                      border: Border.all(color: Colors.pink),
                    ),
                    child: Text(
                      Platform.isAndroid ? AppLocalizations.of(context)!.exit_app : AppLocalizations.of(context)!.dismiss,
                      style: const TextStyle(color: Colors.pink, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                ),
                // Re-check / Reload Button
                TextButton(
                  onPressed: () => _initConnectivity(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: const Color(0xFFF39C12),
                    ),
                    child: Text(
                      AppLocalizations.of(context)!.retry,
                      style: TextStyle(color: Color(0xFF0F2137), fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}