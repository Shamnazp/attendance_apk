import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:ziya_attendence_app/Authentication/view_models/login_viewmodel.dart';
import 'package:ziya_attendence_app/Check_in-out_section/models/punch_in_out_model.dart';
import 'package:ziya_attendence_app/Check_in-out_section/services/punch_in_out_service.dart';

class CheckInOutCardController extends ChangeNotifier {
  final LoginViewModel _loginVM;
  PunchInOutService? _attendanceService;
  BuildContext? _context;

  CheckInOutCardController({
    required LoginViewModel loginVM,
    BuildContext? context,
  }) : _loginVM = loginVM {
    if (context != null) {
      _context = context;
      _attendanceService = PunchInOutService(loginVM: _loginVM);
      _safeLoadAttendance();
    }
  }

  void updateContext(BuildContext context) {
    _context = context;
    _attendanceService = PunchInOutService(loginVM: _loginVM);
    _safeLoadAttendance();
  }

  void updateLoginVM(LoginViewModel loginVM, {BuildContext? context}) {
    if (context != null) _context = context;
    _attendanceService = PunchInOutService(loginVM: loginVM);
    _safeLoadAttendance();
  }

  /// Only load attendance if token & service are valid
  Future<void> _safeLoadAttendance() async {
    final token = await _loginVM.getValidAccessToken();
    if (token == null || token.isEmpty) return;
    await loadAttendance();
  }

  AttendanceRecord? todayRecord;
  bool isLoading = false;
  bool isVerifying = false;
  String location = "Unknown";
  double latitude = 0.0;
  double longitude = 0.0;
  String _workMode = "Office"; // Default
  String get workMode => _workMode;

  bool get canPunchIn => !isCheckedIn && !isLoading && !isVerifying;
  bool get canPunchOut =>
      isCheckedIn && !isCheckedOut && !isLoading && !isVerifying;

  bool get isNotCheckedIn =>
      todayRecord == null ||
      (todayRecord?.inTime == null && todayRecord?.outTime == null);
  bool get isCheckedIn =>
      todayRecord?.inTime != null &&
      (todayRecord?.outTime == null ||
          todayRecord!.inTime!.isAfter(todayRecord!.outTime!));
  bool get isCheckedOut =>
      todayRecord?.outTime != null &&
      (todayRecord!.outTime!.isAfter(todayRecord?.inTime ?? DateTime(0)));

  String? get checkInTime =>
      todayRecord?.inTime != null ? _formatTime(todayRecord!.inTime!) : null;
  String? get checkOutTime =>
      todayRecord?.outTime != null ? _formatTime(todayRecord!.outTime!) : null;

  String _formatTime(DateTime dt) => DateFormat('hh:mm a').format(dt.toLocal());

  Future<void> loadAttendance() async {
    if (_attendanceService == null) return;

    isLoading = true;
    notifyListeners();

    try {
      final records = await _attendanceService!.fetchAttendance();
      final todayDate = DateFormat("yyyy-MM-dd").format(DateTime.now());
      final todayRecords =
          records.where((r) => r.date.startsWith(todayDate)).toList();

      if (todayRecords.isNotEmpty) {
        final latestSession = todayRecords.lastWhere(
          (r) => r.punchIn || r.outTime == null,
          orElse: () => todayRecords.last,
        );
        todayRecord = latestSession;
        _workMode = latestSession.attendanceType ?? "Office";

        await _updateLocationFromRecord();
      } else {
        todayRecord = null;
        _workMode = "Office";
      }
    } catch (e) {
      debugPrint("loadAttendance error: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateTodayRecord({required bool isPunchIn}) async {
    if (_attendanceService == null) return;

    isLoading = true;
    notifyListeners();

    final now = DateTime.now();
    final latestLocation = await getLocation();

    final punchTime =
        "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}";
    final int employeeId = int.tryParse(_loginVM.user?.employeeId ?? '0') ?? 0;
    final String todayDate = DateFormat("yyyy-MM-dd").format(now);

    final payload = {
      "employee": employeeId,
      "date": todayDate,
      "time": punchTime,
      "latitude": latitude,
      "longitude": longitude,
      "location": latestLocation,
    };

    try {
      Map<String, dynamic> response;
      if (isPunchIn) {
        response = await _attendanceService!.punchIn(payload);
      } else {
        response = await _attendanceService!.punchOut(payload);
      }

      if (response["success"] == true) {
        _workMode =
            ((response["attendance_type"]?.toString() ?? "Office")
                        .toLowerCase() ==
                    "office")
                ? "Office"
                : "Remote";

        todayRecord = AttendanceRecord(
          id: response["attendance_id"] ?? 0,
          employee: employeeId,
          date: todayDate,
          location: latestLocation,
          latitude: latitude,
          longitude: longitude,
          punchIn: isPunchIn,
          inTime: isPunchIn ? now : todayRecord?.inTime,
          outTime: !isPunchIn ? now : todayRecord?.outTime,
          status: "Present",
          attendanceType: _workMode,
        );

        notifyListeners();
        await loadAttendance();
      } else {
        throw Exception(response["message"] ?? "Punch failed");
      }
    } catch (e) {
      debugPrint("Punch error: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _updateLocationFromRecord() async {
    if (todayRecord == null) return;

    String loc = todayRecord?.location ?? location;
    double lat = todayRecord?.latitude ?? latitude;
    double long = todayRecord?.longitude ?? longitude;

    if (loc.contains(',') && !loc.contains(RegExp(r'[a-zA-Z]'))) {
      try {
        final locParts = loc.split(',').map((e) => e.trim()).toList();
        lat = double.tryParse(locParts[0]) ?? lat;
        long = double.tryParse(locParts[1]) ?? long;

        final placemarks = await placemarkFromCoordinates(lat, long);
        if (placemarks.isNotEmpty) {
          final place = placemarks.first;
          loc =
              "${place.subLocality ?? ''}, ${place.locality ?? place.subAdministrativeArea ?? 'Unknown'}, ${place.administrativeArea ?? ''}";
        } else {
          loc = "Unknown";
        }
      } catch (_) {
        loc = "Unknown";
      }
    }

    todayRecord = todayRecord?.copyWith(
      location: loc,
      latitude: lat,
      longitude: long,
      attendanceType: _workMode,
    );
    location = loc;
    latitude = lat;
    longitude = long;
    notifyListeners();
  }

  Future<String> getLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        await Geolocator.openLocationSettings();
        serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) return "Location Disabled";
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return "Permission Denied";
      }
      if (permission == LocationPermission.deniedForever)
        return "Permission Permanently Denied";

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
      );
      latitude = pos.latitude;
      longitude = pos.longitude;

      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final addressParts =
            [
              place.subLocality,
              place.locality,
              place.administrativeArea,
              place.country,
            ].where((e) => e != null && e.isNotEmpty).toList();
        location = addressParts.join(', ');
      } else {
        location =
            "${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}";
      }

      return location;
    } catch (e) {
      debugPrint("getLocation error: $e");
      return "Location Error";
    }
  }
}
