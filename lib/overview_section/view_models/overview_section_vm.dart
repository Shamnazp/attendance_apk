import 'package:flutter/material.dart';
import 'package:ziya_attendence_app/Overview_section/models/overview_model.dart';
import 'package:ziya_attendence_app/Overview_section/services/overview_section_service.dart';

class OverviewViewModel extends ChangeNotifier {
  final OverviewService _overviewService;

  OverviewViewModel({required OverviewService overviewService})
    : _overviewService = overviewService;

  OverviewModel? _overviewData;
  bool _isLoading = false;
  String _error = '';

  OverviewModel? get overviewData => _overviewData;
  bool get isLoading => _isLoading;
  String get error => _error;

  Future<void> fetchOverview() async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      final data = await _overviewService.fetchOverviewCounts();
      _overviewData = data;
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }
}
