import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:publicpolicyfix/AuthManagers/auth_repo.dart';
import 'package:publicpolicyfix/Views/submit_policy_screen.dart';

import '../Utils/routers.dart';
import '../l10n/app_localizations.dart';

class PoliciesListScreen extends StatefulWidget {
  const PoliciesListScreen({Key? key}) : super(key: key);

  @override
  State<PoliciesListScreen> createState() => _PoliciesListScreenState();
}

class _PoliciesListScreenState extends State<PoliciesListScreen> {

  List<Map<String, dynamic>> listOfPolicyData = [];
  bool _isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    getPolicyList();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F2137),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF0F2137),
        centerTitle: true,
        title: Text(
          AppLocalizations.of(context)!.community_regional_proposals,
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Page Header & Action Bar Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF162C46),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Text(
                    AppLocalizations.of(context)!.community_regional_proposals,
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                   Text(
                    AppLocalizations.of(context)!.explore_reviews,
                    style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Section Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppLocalizations.of(context)!.all_policy_submissions,
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  AppLocalizations.of(context)!.showing_latest_records,
                  style: TextStyle(color: Colors.white60, fontSize: 11),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Policy List or Empty State
            listOfPolicyData.isNotEmpty
                ? ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: listOfPolicyData.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final policy = listOfPolicyData[index];
                return _buildPolicyCard(policy);
              },
            )
                : _buildEmptyState(),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

// Reusable Card Widget maintaining your exact payload mapping
  Widget _buildPolicyCard(Map<String, dynamic> policy) {
    final title = policy['title'] ?? '';
    final category = policy['category'] ?? '';
    final country = policy['country'] ?? '';
    final status = policy['status'] ?? 'pending';
    final authorName = policy['user']?['name'] ?? 'Anonymous';
    final hasAttachment = policy['attachment_path'] != null;

    bool isApproved = status == 'approved';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF162C46),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold, height: 1.3),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isApproved ? Colors.green.withOpacity(0.2) : Colors.amber.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(
                    color: isApproved ? Colors.greenAccent : Colors.amberAccent,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (hasAttachment) ...[
            const SizedBox(height: 6),
            const Text(
              "📎 Has Attachment",
              style: TextStyle(color: Color(0xFFF39C12), fontSize: 11),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            "$category • $country",
            style: const TextStyle(color: Colors.white60, fontSize: 12),
          ),
          const SizedBox(height: 14),
          const Divider(color: Colors.white12, height: 1),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "By: $authorName",
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
              Text(
                policy['created_at'] != null ? policy['created_at'].toString().substring(0, 10) : '',
                style: const TextStyle(color: Colors.white54, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

// Clean Empty State Widget
  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      alignment: Alignment.center,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF162C46),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white12),
            ),
            child: const Icon(Icons.folder_open_outlined, color: Colors.white38, size: 32),
          ),
          const SizedBox(height: 16),
           Text(
            AppLocalizations.of(context)!.no_policy_submission_found,
            style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
           Text(
            AppLocalizations.of(context)!.be_the_first_to_contribute,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white60, fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }



  Future<void> getPolicyList() async {
    setState(() {
      _isLoading = true;
      errorMessage = '';
    });

    final AuthRepo authRepo = AuthRepo();

    try {

      Response? response = await authRepo.getMyPolicies();

      if (response != null && response.statusCode == 200 && response.data["status"] == "success") {

        var paginationData = response.data["data"];
        List policyList = paginationData["data"] ?? [];

        List<Map<String, dynamic>> data = [];
        for (var item in policyList) {
          data.add(Map<String, dynamic>.from(item));
        }

        setState(() {
          listOfPolicyData = data;
          _isLoading = false;
        });

      } else {
        setState(() {
          errorMessage = 'Failed to load policy submissions.';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'A network error occurred. Please try again.';
        _isLoading = false;
      });
      print('Policies fetch error: $e');
    }
  }
}