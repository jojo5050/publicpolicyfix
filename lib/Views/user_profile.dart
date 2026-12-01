import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../AuthManagers/auth_repo.dart';
import '../Utils/localstorage.dart';
import '../Utils/routers.dart';
import '../l10n/app_localizations.dart';

class UserProfile extends StatefulWidget {
  const UserProfile({Key? key}) : super(key: key);

  @override
  State<UserProfile> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<UserProfile> {
  bool _isLoading = true;
  Map<String, dynamic>? userData;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchUserProfile();
  }


  void _fetchUserProfile() async {
    setState(() {
      _isLoading = true;
      errorMessage = '';
    });

    final AuthRepo authRepo = AuthRepo();
    try {
      Response? response = await authRepo.getUser();

      if (response != null && response.statusCode == 200 && response.data["status"] == "success") {
        setState(() {
          userData = response.data["user"];
          _isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'Failed to load profile data.';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'A network error occurred. Please try again.';
        _isLoading = false;
      });
      print('Profile fetch error: $e');
    }
  }

  Future<void> _handleLogout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    LocalStorage().delete("token");
    LocalStorage().delete("userData");
    LocalStorage().delete("idKey");

    Routers.replaceAllWithName(context, '/login_page');

  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFF39C12)),
      );
    }

    if (errorMessage.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.pink, size: 48),
              const SizedBox(height: 12),
              Text(errorMessage, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() => _isLoading = true);
                  _fetchUserProfile();
                },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF39C12)),
                child: const Text("Retry", style: TextStyle(color: Color(0xFF0F2137), fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      );
    }

    final name = userData?['name'] ?? 'User';
    final email = userData?['email'] ?? '';
    final phone = userData?['phone_number'] ?? 'Not provided';
    final country = userData?['country'] ?? 'Not specified';
    final state = userData?['state'] ?? 'Not specified';
    final city = userData?['city'] ?? 'Not specified';
    final role = userData?['role'] ?? 'Standard Member';

    // Generate initials for avatar placeholder
    final initials = name.isNotEmpty
        ? name.split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join().toUpperCase()
        : 'AP';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Title
          const Text(
            "Account Profile",
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),

          // User Card Banner with Initials Avatar
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF162C46), Color(0xFF1E3A5B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white12),
            ),
            child: Row(
              children: [
                // Avatar Placeholder
                Container(
                  height: 64,
                  width: 64,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF39C12).withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFF39C12), width: 2),
                  ),
                  child: Center(
                    child: Text(
                      initials,
                      style: const TextStyle(color: Color(0xFFF39C12), fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF39C12).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          role.toUpperCase(),
                          style: const TextStyle(color: Color(0xFFF39C12), fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Details Section Title
           Text(
            AppLocalizations.of(context)!.personal_regional_details,
            style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          // Details List Tiles Container
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF162C46),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
            ),
            child: Column(
              children: [
                _buildProfileRow(Icons.phone_outlined, "Phone Number", phone),
                _divider(),
                _buildProfileRow(Icons.public_outlined, "Country", country),
                _divider(),
                _buildProfileRow(Icons.map_outlined, "State / Region", state),
                _divider(),
                _buildProfileRow(Icons.location_city_outlined, "City", city),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Logout Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _handleLogout(context),
              icon: const Icon(Icons.logout, color: Colors.pinkAccent, size: 18),
              label: Text(AppLocalizations.of(context)!.sign_out, style: TextStyle(color: Colors.pinkAccent, fontWeight: FontWeight.bold)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.pinkAccent, width: 1),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFF39C12), size: 20),
          const SizedBox(width: 14),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13)),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Divider(height: 1, thickness: 1, color: Colors.white.withOpacity(0.05));
  }
}
