import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:ziya_attendence_app/Check_in-out_section/services/qr_code_verification_service.dart';
import 'package:ziya_attendence_app/Check_in-out_section/view_models/checkInOut_card_vm.dart';

class QrVerificationViewModel extends ChangeNotifier {
  final QrVerificationService _service;
  final CheckInOutCardController _checkInOutController;

  bool isLoading = false;
  String? errorMessage;
  Map<String, dynamic>? lastResponse;

  bool punchInDone = false;
  bool punchOutDone = false;

  QrVerificationViewModel({
    required QrVerificationService service,
    required CheckInOutCardController checkInOutController,
  }) : _service = service,
       _checkInOutController = checkInOutController;

  bool get canPunchIn => !punchInDone && !isLoading;
  bool get canPunchOut => punchInDone && !punchOutDone && !isLoading;

  Future<bool> punchIn({
    required String qrCode,
    required double latitude,
    required double longitude,
  }) async {
    return _handlePunch(
      request:
          () => _service.punchInWithQR(
            qrCode: qrCode,
            latitude: latitude,
            longitude: longitude,
          ),
      isPunchIn: true,
    );
  }

  Future<bool> punchOut({
    required String qrCode,
    required double latitude,
    required double longitude,
  }) async {
    return _handlePunch(
      request:
          () => _service.punchOutWithQR(
            qrCode: qrCode,
            latitude: latitude,
            longitude: longitude,
          ),
      isPunchIn: false,
    );
  }

  Future<bool> _handlePunch({
    required Future<Response?> Function() request,
    required bool isPunchIn,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final response = await request();
      lastResponse = response?.data;

      if (response != null &&
          response.statusCode == 200 &&
          response.data["status"] == "success") {
        if (isPunchIn)
          punchInDone = true;
        else
          punchOutDone = true;

        await _checkInOutController.loadAttendance();
        notifyListeners();
        return true;
      } else {
        errorMessage = response?.data["message"] ?? "Unexpected error";

        if (isPunchIn && errorMessage?.contains("Already punched-in") == true)
          punchInDone = true;

        if (!isPunchIn && errorMessage?.contains("Already punched-out") == true)
          punchOutDone = true;

        notifyListeners();
        return false;
      }
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
