// lib/viewmodels/about_us_view_model.dart

import 'package:flutter/material.dart';
import '../models/about_us_section_model.dart';
import '../services/about_us_service.dart';

class AboutUsViewModel extends ChangeNotifier {
  final AboutUsService _aboutUsService;

  // --- State Variables ---
  bool _isLoading = false;
  String? _errorMessage;
  String _pageTitle = "About Us";
  List<AboutUsSection> _sections = [];

  // --- Getters for the View ---
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get pageTitle => _pageTitle;
  List<AboutUsSection> get sections => _sections;

  // --- Constructor ---
  AboutUsViewModel({required AboutUsService aboutUsService})
    : _aboutUsService = aboutUsService {
    fetchAboutUsData();
  }

  // --- Fetching Logic ---
  Future<void> fetchAboutUsData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final rawData = await _aboutUsService.fetchRawAboutUsContent();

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

      _errorMessage = 'Could not load data: $rawMessage';
      debugPrint('Error fetching About Us: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- Data Structuring Logic (FINAL) ---
  void _processContent(String apiTitle, String rawContent) {
    _pageTitle = apiTitle;

    // 1. Normalize the content to handle API formatting issues while preserving intentional line breaks.
    final String normalizedContent =
        rawContent
            .replaceAll(r'\r\n', '\n') // Standardize line endings (\r\n -> \n)
            .replaceAll(
              RegExp(r'\n\s+'),
              '\n',
            ) // Remove excessive spaces/indentation after a newline (critical for bullet points)
            .replaceAll(
              RegExp(r'\n{3,}'),
              '\n\n',
            ) // Consolidate multiple newlines to two (for paragraph breaks)
            .trim();

    List<AboutUsSection> newSections = [];

    // Define custom section markers (case sensitive)
    const String keyHighlightsMarker = "Key Highlights";
    const String whySlamsTrackMarker = "Why Slams Track?";

    String contentToProcess = normalizedContent;

    // --- 2. Extract Introduction section ---
    int firstMarkerIndex = contentToProcess.indexOf(keyHighlightsMarker);

    if (firstMarkerIndex != -1) {
      // Introduction
      String introContent =
          contentToProcess.substring(0, firstMarkerIndex).trim();
      if (introContent.isNotEmpty) {
        newSections.add(
          AboutUsSection(title: "Introduction", content: introContent),
        );
      }

      // Move pointer past the Introduction text
      contentToProcess = contentToProcess.substring(firstMarkerIndex).trim();

      // --- 3. Split remaining content by the 'Why Slams Track?' marker ---
      List<String> remainingBlocks = contentToProcess.split(
        whySlamsTrackMarker,
      );

      // Block 1: Key Highlights content (including the title itself)
      String highlightsBlock = remainingBlocks[0].trim();
      if (highlightsBlock.isNotEmpty) {
        String highlightsContent =
            highlightsBlock.replaceFirst(keyHighlightsMarker, '').trim();

        if (highlightsContent.isNotEmpty) {
          newSections.add(
            AboutUsSection(
              title: keyHighlightsMarker,
              content: highlightsContent,
            ),
          );
        }
      }

      // Block 2: Why Slams Track? content
      if (remainingBlocks.length > 1) {
        String whySlamsBlock = remainingBlocks[1].trim();

        if (whySlamsBlock.isNotEmpty) {
          newSections.add(
            AboutUsSection(title: whySlamsTrackMarker, content: whySlamsBlock),
          );
        }
      }
    } else {
      // Fallback if no markers found
      newSections.add(
        AboutUsSection(title: apiTitle, content: normalizedContent),
      );
    }

    _sections = newSections;
  }
}
