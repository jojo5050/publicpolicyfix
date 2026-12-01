import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:publicpolicyfix/Views/posts_feeds_screen.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../AuthManagers/auth_repo.dart';
import '../Models/policy_item.dart';
import '../Models/post_model.dart';
import '../Utils/localstorage.dart';
import '../Utils/routers.dart';
import '../l10n/app_localizations.dart';
import 'country_chat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<PostCategory> _postCategories = [];
  List<PolicyItem> _policies = [];
  bool _isLoadingPolicies = true;
  String? _policiesError;


  @override
  void initState() {
    _loadPostCategories();
    _loadPolicies();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Header Row
        Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left: App Logo & Welcome Title
          Expanded(
            child: Row(
              children: [
                Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF39C12).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFF39C12).withOpacity(0.3)),
                  ),
                  child: const Icon(Icons.public, color: Color(0xFFF39C12), size: 20),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.welcome_label,
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        AppLocalizations.of(context)!.policy_inovator,
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          InkWell(
            onTap: () {
              navigateToCountryChatRoom(context);
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF162C46),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFF39C12).withOpacity(0.35)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.forum_rounded, color: Color(0xFFF39C12), size: 18),
                  SizedBox(width: 6),
                  Text(
                    "Chat Room",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),SizedBox(width: 1.w,),
          PopupMenuButton<String>(
            icon: const Icon(
              Icons.article_outlined,
              color: Color(0xFFF39C12), // Gold icon
            ),
            color: const Color(0xFF0F2137), // Navy card background
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: Color(0xFF1E3A5F)),
            ),
            tooltip: 'Posts & Publications',
            onSelected: (selectedValue) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PostsFeedScreen(
                    initialCategorySlug: selectedValue == 'all' ? null : selectedValue,
                    categories: _postCategories,
                  ),
                ),
              );
            },
            itemBuilder: (context) => [
              const PopupMenuItem<String>(
                value: 'all',
                child: Row(
                  children: [
                    Icon(Icons.grid_view_rounded, size: 18, color: Color(0xFFF39C12)),
                    SizedBox(width: 10),
                    Text(
                      'All Posts & Publications',
                      style: TextStyle(
                        color: Color(0xFFFFFFFF),
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
              ),
              const PopupMenuDivider(height: 8),
              ..._postCategories.map(
                    (cat) => PopupMenuItem<String>(
                  value: cat.slug,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          cat.label,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFFFFFFFF),
                            fontWeight: FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF39C12).withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${cat.count}',
                          style: const TextStyle(
                            color: Color(0xFFF5B041),
                            fontWeight: FontWeight.w700,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          )
        ],),
          const SizedBox(height: 24),

          // Active Initiative Banner Card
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF39C12).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    AppLocalizations.of(context)!.continatal_focus,
                    style: const TextStyle(
                      color: Color(0xFFF39C12),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  AppLocalizations.of(context)!.digital_trade_sme,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  AppLocalizations.of(context)!.contribute_regional_recommendations,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Section Title: Recent Public Submissions
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context)!.trending_policy_fixes,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              GestureDetector(
                onTap: _loadPolicies,
                child: Text(
                  AppLocalizations.of(context)!.view_all,
                  style: const TextStyle(
                    color: Color(0xFFF39C12),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (_isLoadingPolicies)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: CircularProgressIndicator(color: Color(0xFFF39C12)),
              ),
            )
          else if (_policiesError != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF162C46),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      _policiesError!,
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ),
                  TextButton(
                    onPressed: _loadPolicies,
                    child:  Text(
                    AppLocalizations.of(context)!.retry,
                      style: TextStyle(color: Color(0xFFF39C12), fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            )
          else if (_policies.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF162C46),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.05)),
                ),
                child: Text(
                  AppLocalizations.of(context)!.no_submitted_policy_found_yet,
                  style: TextStyle(color: Colors.white60, fontSize: 13),
                ),
              )
            else
              ListView.builder(
                itemCount: _policies.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) => _buildPolicyCard(_policies[index]),
              ),
        ],
      ),
    );
  }

  Widget _buildTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF0F2137),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.white12),
      ),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white60, fontSize: 10),
      ),
    );
  }

  Future<void> navigateToCountryChatRoom(BuildContext context) async {
    final storedUser = await LocalStorage().fetch("userData");
    String country = (storedUser?["country"] ?? "").toString().trim();
    String name = (storedUser?["name"] ?? "").toString().trim();


    if (country.isEmpty || name.isEmpty) {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
        country = country.isEmpty ? (doc.data()?['country'] ?? 'Nigeria').toString() : country;
        name = name.isEmpty ? (doc.data()?['name'] ?? 'Member').toString() : name;
      }
    }

    if (!context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CountryChatScreen(
          userCountry: country,
          userName: name,
        ),
      ),
    );
  }

  Future<void> _loadPostCategories() async {
    final AuthRepo _authRepo = AuthRepo();
    final response = await _authRepo.getPostCategories();
    if (response != null && response.statusCode == 200 && response.data is Map) {
      final List rawList = (response.data['categories'] as List?) ?? [];
      if (!mounted) return;
      setState(() {
        _postCategories = rawList
            .map((item) => PostCategory.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      });
    }
  }

  Future<void> _loadPolicies() async {
    setState(() {
      _isLoadingPolicies = true;
      _policiesError = null;
    });

    final AuthRepo _authRepo = AuthRepo();

    try {
      final response = await _authRepo.getPolicyList();

      if (response != null && response.statusCode == 200 && response.data is Map) {
        final Map<String, dynamic> body = Map<String, dynamic>.from(response.data);
        final dynamic dataField = body['data'];

        final List rawList = dataField is Map && dataField['data'] is List
            ? (dataField['data'] as List)
            : (dataField is List ? dataField : []);

        if (!mounted) return;
        setState(() {
          _policies = rawList
              .map((item) => PolicyItem.fromJson(Map<String, dynamic>.from(item)))
              .toList();
          _isLoadingPolicies = false;
        });
      } else {
        if (!mounted) return;
        setState(() {
          _policiesError = 'Could not load policies.';
          _isLoadingPolicies = false;
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _policiesError = 'Unable to reach server.';
        _isLoadingPolicies = false;
      });
    }
  }

  Widget _buildPolicyCard(PolicyItem policy) {
    return InkWell(
      onTap: () => _showPolicyDetailsSheet(policy),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF162C46),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Author + Timestamp
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: const Color(0xFF1E3A5B),
                        child: Text(
                          policy.authorInitial,
                          style: const TextStyle(
                            color: Color(0xFFF39C12),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          policy.authorName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  policy.timeAgo,
                  style: const TextStyle(color: Colors.white38, fontSize: 10),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Title
            Text(
              policy.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),

            // Summary
            Text(
              policy.summary,
              style: const TextStyle(color: Colors.white60, fontSize: 13),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            // Optional Target Agency Pill (shows once escalated/assigned)
            if (policy.targetAgency != null) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.account_balance_outlined,
                    size: 13,
                    color: Color(0xFFF39C12),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      policy.targetAgency!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFF5B041),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 14),

            // Footer: Category, Country & Status Pill (replaces Like button)
            Row(
              children: [
                Flexible(child: _buildTag(policy.category)),
                const SizedBox(width: 6),
                _buildTag(policy.country),
                const SizedBox(width: 8),
                _buildStatusBadge(policy),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(PolicyItem policy) {
    final color = policy.statusColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            policy.statusLabel,
            style: TextStyle(
              color: color,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  void _showPolicyDetailsSheet(PolicyItem policy) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0F2137),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.72,
          minChildSize: 0.5,
          maxChildSize: 0.92,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Drag Handle
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 18),
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),

                  // Status & Country Row
                  Row(
                    children: [
                      _buildStatusBadge(policy),
                      const SizedBox(width: 8),
                      _buildTag(policy.country),
                      const Spacer(),
                      Text(
                        policy.timeAgo,
                        style: const TextStyle(color: Colors.white38, fontSize: 11),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Title
                  Text(
                    policy.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                   "Submitted By ${policy.authorName} • ${policy.category}",
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),

                  // Transparency Box: Target Agency & Admin Remark
                  if (policy.targetAgency != null || policy.adminNote != null) ...[
                    const SizedBox(height: 18),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF162C46),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: policy.statusColor.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.verified_outlined,
                                size: 16,
                                color: policy.statusColor,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                AppLocalizations.of(context)!.advocacy_agency_update,
                                style: TextStyle(
                                  color: policy.statusColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          if (policy.targetAgency != null) ...[
                            const SizedBox(height: 10),
                             Text(
                              AppLocalizations.of(context)!.responsible_agency_ministry,
                              style: TextStyle(
                                color: Colors.white38,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              policy.targetAgency!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          if (policy.adminNote != null) ...[
                            const SizedBox(height: 10),
                             Text(
                              AppLocalizations.of(context)!.official_mark,
                              style: TextStyle(
                                color: Colors.white38,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              policy.adminNote!,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                                height: 1.45,
                              ),
                            ),
                          ],
                          if (policy.statusUpdatedAgo != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Updated ${policy.statusUpdatedAgo}',
                              style: const TextStyle(
                                color: Colors.white38,
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 18),
                   Text(
                    AppLocalizations.of(context)!.proposal_details,
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    policy.summary,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      height: 1.55,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
