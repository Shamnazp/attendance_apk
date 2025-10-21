// lib/viewmodels/privacy_policy_view_model.dart

import 'package:flutter/material.dart';
import 'package:ziya_attendence_app/Settings_screen/models/policy_section.dart';
import '../services/privacy_policy_service.dart'; // Import the Service

class PrivacyPolicyViewModel extends ChangeNotifier {
  final PrivacyPolicyService _policyService;

  // --- State Variables ---
  bool _isLoading = false;
  String? _errorMessage;
  String _policyTitle = "Privacy Policy";
  List<PolicySection> _policySections = [];

  // --- Getters for the View ---
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get policyTitle => _policyTitle;
  List<PolicySection> get policySections => _policySections;

  // --- Constructor ---
  PrivacyPolicyViewModel({required PrivacyPolicyService policyService})
    : _policyService = policyService {
    fetchPrivacyPolicy();
  }

  // --- Fetching Logic ---
  Future<void> fetchPrivacyPolicy() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // 1. Call the service to get raw data
      final rawData = await _policyService.fetchRawPolicyContent();

      // 2. Separate the Title and Content using the delimiter (|)
      final parts = rawData.split('|');
      if (parts.length < 2) {
        throw Exception(
          "Invalid policy data format received from service (missing delimiter).",
        );
      }

      final apiTitle = parts[0];
      final rawContent = parts[1];

      // 3. Process/Parse data into structured sections
      _processPolicyContent(apiTitle, rawContent);
    } catch (e) {
      // Catch exceptions thrown by the service and format the message
      String rawMessage = e
          .toString()
          .replaceAll('Exception: Dio Service Error: ', '')
          .replaceAll('Exception: Service Error: ', '');

      _errorMessage = 'Could not load policy: $rawMessage';
      debugPrint('Error fetching policy: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- Data Structuring Logic ---
  void _processPolicyContent(String apiTitle, String rawContent) {
    _policyTitle = apiTitle;

    if (rawContent.isEmpty) {
      _errorMessage = 'The privacy policy content is empty.';
      return;
    }

    final String normalizedContent = rawContent.replaceAll(r'\r\n', '\n');
    List<PolicySection> sections = [];

    // Regex to find sections starting with a number and a period (\nN.)
    RegExp sectionRegex = RegExp(r'\n(\d+\.)', multiLine: true);
    final match = sectionRegex.firstMatch(normalizedContent);
    int firstSectionIndex = match?.start ?? -1;

    if (firstSectionIndex != -1) {
      // Extract Introduction
      String introText =
          normalizedContent.substring(0, firstSectionIndex).trim();
      if (introText.isNotEmpty) {
        sections.add(PolicySection(title: "Introduction", content: introText));
      }

      // Extract numbered sections
      final rawSections = normalizedContent.substring(firstSectionIndex);
      // Split by the pattern "\nN." without losing the title part
      List<String> splitSections = rawSections.split(RegExp(r'\n(?=\d+\.)'));

      for (var rawSection in splitSections) {
        rawSection = rawSection.trim();
        if (rawSection.isEmpty) continue;

        final titleEndIndex = rawSection.indexOf('\n');

        if (titleEndIndex != -1) {
          String title = rawSection.substring(0, titleEndIndex).trim();
          String content = rawSection.substring(titleEndIndex + 1).trim();
          sections.add(PolicySection(title: title, content: content));
        } else {
          sections.add(PolicySection(title: rawSection, content: ''));
        }
      }
    } else {
      // Fallback: Treat as one block
      sections.add(
        PolicySection(
          title: "Policy Details",
          content: normalizedContent.trim(),
        ),
      );
    }

    _policySections = sections;
  }
}
