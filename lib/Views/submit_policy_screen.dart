import 'dart:io';

import 'package:csc_picker_plus/csc_picker_plus.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../AuthManagers/auth_repo.dart';
import '../l10n/app_localizations.dart';

class SubmitPolicyScreen extends StatefulWidget {
  const SubmitPolicyScreen({Key? key}) : super(key: key);

  @override
  State<SubmitPolicyScreen> createState() => _SubmitPolicyScreenState();
}

class _SubmitPolicyScreenState extends State<SubmitPolicyScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _lgaTextController = TextEditingController();

  File? _selectedFile;
  bool _isSubmitting = false;

  String? userCountryValue;
  String? userStateValue;
  String? userCityValue;

  final List<String> _categories = [
    'ICT & Digital Economy',
    'Trade & Regional Integration',
    'Agriculture & Food Security',
    'Education & Human Capital',
    'Energy & Infrastructure',
    'Healthcare & Governance'
  ];

  final List<Map<String, String>> _scopes = [
    {'value': 'national', 'label': 'National Policy'},
    {'value': 'state', 'label': 'State / Provincial Policy'},
    {'value': 'local', 'label': 'Municipal / Local Government (LGA)'},
    {'value': 'regional', 'label': 'Regional Bloc (ECOWAS, EAC, SADC)'},
    {'value': 'continental', 'label': 'Pan-African (AU / AfCFTA)'},
  ];

  String? _selectedCategory;
  String _selectedScope = 'national';


  Future<void> _pickDocument() async {
    try {
      final PlatformFile? file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );

      if (file != null && file.path != null) {
        setState(() {
          _selectedFile = File(file.path!);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error picking file: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    try {
      final authRepo = AuthRepo();

      final response = await authRepo.submitPolicy(
        title: _titleController.text.trim(),
        category: _selectedCategory ?? 'ICT & Digital Economy',
        targetScope: 'national',
        country: userCountryValue ?? '',
        targetStateText: userStateValue ?? '',
        targetLgaText: _lgaTextController.text.trim(),
        description: _descriptionController.text.trim(),
        attachment: _selectedFile,
      );

      if (response != null &&
          response.statusCode == 201 &&
          response.data["status"] == "success") {

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
             SnackBar(
              content: Text(AppLocalizations.of(context)!.policy_fix_submitted,),
              backgroundColor: Colors.green,
            ),
          );

          // Clear the form fields and reset state
          _titleController.clear();
          _descriptionController.clear();
          _lgaTextController.clear();
          setState(() {
            _selectedFile = null;
            _selectedCategory = null;
            userCountryValue = null;
            userStateValue = null;
          });
        }
      } else {
        print("Response error: ${response?.data}");
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response?.data["message"] ?? AppLocalizations.of(context)!.failed_to_submit_policy_fix,),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print("Upload exception: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("A network error occurred. Please try again."),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _countryController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F2137),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               Text(
                AppLocalizations.of(context)!.share_a_policy_fix,
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
               Text(
                AppLocalizations.of(context)!.submit_actionable_policy,
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 24),
      
              _buildLabel(AppLocalizations.of(context)!.policy_title, ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: _inputDecoration("e.g., E-Commerce Tax Harmonization"),
                validator: (value) => value == null || value.isEmpty ? 'Please enter a title' : null,
              ),
              const SizedBox(height: 16),
              // Governance Scope
              _buildLabel(AppLocalizations.of(context)!.governance_scope, ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedScope,
                dropdownColor: const Color(0xFF162C46),
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: _inputDecoration(AppLocalizations.of(context)!.select_governance_scope, ),
                items: _scopes.map((scope) => DropdownMenuItem(value: scope['value'], child: Text(scope['label']!))).toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedScope = val!;
                  });
                },
              ),
              const SizedBox(height: 16),
      
              _buildLabel(AppLocalizations.of(context)!.sector_category, ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                dropdownColor: const Color(0xFF162C46),
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: _inputDecoration(AppLocalizations.of(context)!.select_sector_category, ),
                hint:  Text(
                    AppLocalizations.of(context)!.select_sector_category,
                  style: TextStyle(color: Colors.white54, fontSize: 14),
                ),
                items: _categories.map((cat) {
                  return DropdownMenuItem(value: cat, child: Text(cat));
                }).toList(),
                onChanged: (val) => setState(() => _selectedCategory = val),
                validator: (value) => value == null ? AppLocalizations.of(context)!.please_select_a_category : null,
              ),
              const SizedBox(height: 16),
      
              _buildLabel(AppLocalizations.of(context)!.target_country_region,),
              const SizedBox(height: 8),
      
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.white24),
                ),
                child: CSCPickerPlus(
                  showCities: false,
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
                 /* onCityChanged: (value) {
                    userCityValue = value;
                  },*/
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _lgaTextController,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: _inputDecoration(AppLocalizations.of(context)!.enter_lga_or_district,),
                validator: (value) => value == null || value.isEmpty ? AppLocalizations.of(context)!.please_enter_country_or_scope : null,
              ),
              const SizedBox(height: 16),
      
              _buildLabel(AppLocalizations.of(context)!.policy_description,),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                maxLines: 5,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: _inputDecoration(AppLocalizations.of(context)!.describe_the_challenge_and_fix,),
                validator: (value) => value == null || value.isEmpty ? 'Please enter policy description' : null,
              ),
              const SizedBox(height: 20),
      
              _buildLabel(AppLocalizations.of(context)!.supporting_document),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF162C46),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white12),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF39C12).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.attach_file, color: Color(0xFFF39C12), size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _selectedFile != null
                                ? _selectedFile!.path.split('/').last
                                : AppLocalizations.of(context)!.upload_pdf_or_image,
                            style: TextStyle(
                              color: _selectedFile != null ? Colors.white : Colors.white60,
                              fontSize: 13,
                              fontWeight: _selectedFile != null ? FontWeight.bold : FontWeight.normal,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (_selectedFile != null)
                             Text(AppLocalizations.of(context)!.ready_to_upload, style: TextStyle(color: Colors.greenAccent, fontSize: 10)),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: _pickDocument,
                      child: const Text("Browse", style: TextStyle(color: Color(0xFFF39C12), fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
      
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF39C12),
                    foregroundColor: const Color(0xFF0F2137),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                      : Text(
                    AppLocalizations.of(context)!.submit_policy_fix,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
      filled: true,
      fillColor: const Color(0xFF162C46),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white.withOpacity(0.08))),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white.withOpacity(0.08))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFF39C12))),
    );
  }
}