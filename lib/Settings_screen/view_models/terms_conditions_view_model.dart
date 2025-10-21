import 'package:flutter/material.dart';
import '../models/terms_conditions_section_model.dart';
import '../services/terms_conditions_service.dart';

class TermsConditionsViewModel extends ChangeNotifier {
  final TermsConditionsService _termsService;

  // --- State Variables ---
  bool _isLoading = false;
  String? _errorMessage;
  String _pageTitle = "Terms & Conditions";
  List<TermsConditionsSection> _sections = [];

  // --- Getters for the View ---
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get pageTitle => _pageTitle;
  List<TermsConditionsSection> get sections => _sections;

  // --- Constructor ---
  TermsConditionsViewModel({required TermsConditionsService termsService})
    : _termsService = termsService {
    fetchTermsData();
  }

  // --- Fetching Logic ---
  Future<void> fetchTermsData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final rawData = await _termsService.fetchRawTermsContent();

      final parts = rawData.split('|');
      if (parts.length < 2) {
        throw Exception("Invalid data format.");
      }

      final apiTitle = parts[0];
      final rawContent = parts[1];

      _processContent(apiTitle, rawContent);
    } catch (e) {
      String rawMessage = e
          .toString()
          .replaceAll('Exception: Dio Service Error: ', '')
          .replaceAll('Exception: Service Error: ', '');

      _errorMessage = 'Could not load terms: $rawMessage';
      debugPrint('Error fetching terms: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- Data Structuring Logic ---
  void _processContent(String apiTitle, String rawContent) {
    _pageTitle = apiTitle;

    if (rawContent.isEmpty) {
      _errorMessage = 'The Terms & Conditions content is empty.';
      return;
    }

    // 1. Normalize content
    final String normalizedContent =
        rawContent
            .replaceAll(r'\r\n', '\n')
            .replaceAll(RegExp(r'\n{3,}'), '\n\n')
            .trim();

    List<TermsConditionsSection> newSections = [];

    // Regex to find the first numbered section
    RegExp sectionRegex = RegExp(r'\n(\d+\.)', multiLine: true);
    final match = sectionRegex.firstMatch(normalizedContent);
    int firstSectionIndex = match?.start ?? -1;

    String contentToProcess = normalizedContent;

    // Intro Section
    if (firstSectionIndex > 0) {
      String introContent =
          normalizedContent.substring(0, firstSectionIndex).trim();
      if (introContent.isNotEmpty) {
        newSections.add(
          TermsConditionsSection(title: apiTitle, content: introContent),
        );
      }
      contentToProcess = normalizedContent.substring(firstSectionIndex);
    } else if (firstSectionIndex == -1) {
      newSections.add(
        TermsConditionsSection(title: apiTitle, content: normalizedContent),
      );
      _sections = newSections;
      return;
    }

    // Numbered Sections
    List<String> splitSections = contentToProcess.split(RegExp(r'\n(?=\d+\.)'));

    for (var rawSection in splitSections) {
      rawSection = rawSection.trim();
      if (rawSection.isEmpty) continue;

      final titleEndIndex = rawSection.indexOf('\n');

      if (titleEndIndex != -1) {
        String title = rawSection.substring(0, titleEndIndex).trim();
        String content = rawSection.substring(titleEndIndex + 1).trim();
        newSections.add(TermsConditionsSection(title: title, content: content));
      } else {
        newSections.add(TermsConditionsSection(title: rawSection, content: ''));
      }
    }

    _sections = newSections;
  }
}
