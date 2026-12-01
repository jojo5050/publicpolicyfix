import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

class SuboptimalPolicyScreen extends StatefulWidget {
  const SuboptimalPolicyScreen({Key? key}) : super(key: key);

  @override
  State<SuboptimalPolicyScreen> createState() => _SuboptimalPolicyScreenState();
}

class _SuboptimalPolicyScreenState extends State<SuboptimalPolicyScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedOffice;
  String? _selectedTenure;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
          AppLocalizations.of(context)!.executive_accountability_index,
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Header Section
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF39C12).withOpacity(0.1),
                      border: Border.all(color: const Color(0xFFF39C12).withOpacity(0.3)),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      AppLocalizations.of(context)!.executive_accountability_archive,
                      style: TextStyle(color: Color(0xFFF39C12), fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 12),
                   Text(
                     AppLocalizations.of(context)!.leadership_track_record,
                    style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, height: 1.2),
                  ),
                  const SizedBox(height: 8),
                   Text(
                    AppLocalizations.of(context)!.tracking_past_and_current,
                    style: TextStyle(color: Colors.grey, fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Data Collection Status Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF162C46).withOpacity(0.8),
                border: Border.all(color: const Color(0xFFF39C12).withOpacity(0.3)),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF39C12).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.info_outline, color: Color(0xFFF39C12), size: 18),
                      ),
                      const SizedBox(width: 10),
                       Expanded(
                        child: Text(
                          AppLocalizations.of(context)!.active_registry,
                          style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                   Text(
                    AppLocalizations.of(context)!.research_teams_are_verifying,
                    style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.3),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        // Navigate to submission form
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFF39C12),
                        side: BorderSide(color: const Color(0xFFF39C12).withOpacity(0.4)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      icon: const Icon(Icons.add, size: 16),
                      label:  Text(AppLocalizations.of(context)!.submit_audit_evidence, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Search & Filter Controls
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF162C46).withOpacity(0.6),
                border: Border.all(color: Colors.white12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    decoration: _inputDecoration(AppLocalizations.of(context)!.search_leader_name_state, Icons.search),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _selectedOffice,
                    dropdownColor: const Color(0xFF162C46),
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    decoration: _inputDecoration(AppLocalizations.of(context)!.all_executive_offices, null),
                    items: [
                      DropdownItemModel(value: 'governor', label: 'State / Regional Governors'),
                      DropdownItemModel(value: 'minister', label: 'Cabinet Ministers'),
                      DropdownItemModel(value: 'head_of_state', label: 'Heads of State'),
                    ],
                    onChanged: (val) => setState(() => _selectedOffice = val),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _selectedTenure,
                    dropdownColor: const Color(0xFF162C46),
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    decoration: _inputDecoration("All Tenures", null),
                    items: [
                      DropdownItemModel(value: 'current', label: 'Current Officeholders'),
                      DropdownItemModel(value: 'past', label: 'Past Administrations'),
                    ],
                    onChanged: (val) => setState(() => _selectedTenure = val),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF162C46),
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white24),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: Text(AppLocalizations.of(context)!.search_archive, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Scorecards Section Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text("Baseline Profiles", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                Text("Showing initial benchmarks", style: TextStyle(color: Colors.white60, fontSize: 11)),
              ],
            ),
            const SizedBox(height: 16),

            // Profile Card 1
            _buildScorecard(
              governorTitle: "Regional Governor A",
              tenure: "2019 – 2023 • Past Administration",
              badgeText: "High Policy Gap",
              badgeColor: Colors.redAccent,
              sector: "Infrastructure & Fiscal",
              finding: "Launched 4 major industrial park policies with full budgetary allocation, but left 75% uncompleted at tenure end without audit disclosures.",
              deliveryRate: 28,
              rateColor: Colors.redAccent,
              pledgesCount: 14,
            ),
            const SizedBox(height: 16),

            // Profile Card 2
            _buildScorecard(
              governorTitle: "Regional Governor B",
              tenure: "2023 – Present • Incumbent",
              badgeText: "Suboptimal Execution",
              badgeColor: const Color(0xFFF39C12),
              sector: "Agric & Healthcare",
              finding: "Enacted primary healthcare reform bill on schedule, though rural clinic staffing targets lag behind statutory benchmarks by 42%.",
              deliveryRate: 54,
              rateColor: const Color(0xFFF39C12),
              pledgesCount: 19,
            ),
            const SizedBox(height: 16),

            // Add Record Action Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF0F2137),
                border: Border.all(color: Colors.white24, style: BorderStyle.solid),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF39C12).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.add, color: Color(0xFFF39C12), size: 24),
                  ),
                  const SizedBox(height: 12),
                  const Text("Add Leader & Policy Record", style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  const Text(
                    "Have verified legislative records or budget performance data for a public official?",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white60, fontSize: 12, height: 1.3),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF162C46),
                      foregroundColor: const Color(0xFFF39C12),
                      side: const BorderSide(color: Colors.white12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      elevation: 0,
                    ),
                    child: const Text("Contribute Verified Data", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Evaluation Methodology Section
            const Text("How We Benchmark Performance", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text("Evaluated against four non-partisan criteria.", style: TextStyle(color: Colors.white60, fontSize: 12)),
            const SizedBox(height: 16),

            _buildMethodologyCard("01", "Manifesto vs. Gazette", "Comparing campaign policy commitments against formal bills signed or executive orders issued."),
            const SizedBox(height: 10),
            _buildMethodologyCard("02", "Budget Utilization", "Tracking appropriated funds against audited project completion reports."),
            const SizedBox(height: 10),
            _buildMethodologyCard("03", "Policy Continuity", "Documenting abandoned or reversed public projects during administration transitions."),
            const SizedBox(height: 10),
            _buildMethodologyCard("04", "Citizen Audit", "Cross-referencing official claims with independent civil society field reports."),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData? icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
      prefixIcon: icon != null ? Icon(icon, color: Colors.white38, size: 18) : null,
      filled: true,
      fillColor: const Color(0xFF0F2137),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white12)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFF39C12))),
    );
  }

  Widget _buildScorecard({
    required String governorTitle,
    required String tenure,
    required String badgeText,
    required Color badgeColor,
    required String sector,
    required String finding,
    required int deliveryRate,
    required Color rateColor,
    required int pledgesCount,
  }) {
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
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF0F2137),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white12),
                ),
                alignment: Alignment.center,
                child: const Text("GOV", style: TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(governorTitle, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text(tenure, style: const TextStyle(color: Colors.white60, fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: badgeColor.withOpacity(0.3)),
                ),
                child: Text(badgeText, style: TextStyle(color: badgeColor, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(sector, style: const TextStyle(color: Colors.white70, fontSize: 10)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            finding,
            style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.4),
          ),
          const SizedBox(height: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Verified Policy Delivery", style: TextStyle(color: Colors.white60, fontSize: 11)),
                  Text("$deliveryRate%", style: TextStyle(color: rateColor, fontSize: 11, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: deliveryRate / 100,
                  backgroundColor: const Color(0xFF0F2137),
                  valueColor: AlwaysStoppedAnimation<Color>(rateColor),
                  minHeight: 6,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white12, height: 1),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Tracked Pledges: $pledgesCount", style: const TextStyle(color: Colors.white60, fontSize: 11)),
              GestureDetector(
                onTap: () {},
                child: const Text("View Dossier →", style: TextStyle(color: Color(0xFFF39C12), fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMethodologyCard(String number, String title, String desc) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF162C46).withOpacity(0.4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(number, style: const TextStyle(color: Color(0xFFF39C12), fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                const SizedBox(height: 3),
                Text(desc, style: const TextStyle(color: Colors.white60, fontSize: 11, height: 1.3)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DropdownItemModel extends DropdownMenuItem<String> {
  DropdownItemModel({Key? key, required String value, required String label})
      : super(key: key, value: value, child: Text(label));
}