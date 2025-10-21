import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:ziya_attendence_app/Api_service/dio_client.dart';
import 'package:ziya_attendence_app/Authentication/view_models/login_viewmodel.dart';
import 'package:ziya_attendence_app/Check_in-out_section/models/face_verification_result.dart';
import 'package:ziya_attendence_app/Check_in-out_section/services/face_verification_service.dart';
import 'checkInOut_card_vm.dart';

class FaceVerificationViewModel extends ChangeNotifier {
  CameraController? cameraController;
  List<CameraDescription>? cameras;
  bool isLoading = false;
  bool isFlashOn = false;
  int selectedCameraIndex = 0;

  bool _disposed = false;
  bool _isCapturing = false;
  bool _isInitInProgress = false;

  late FaceVerificationService _service;
  late LoginViewModel loginVM;
  late CheckInOutCardController checkInOutController;
  final DioClient _dioClient;

  FaceVerificationViewModel({
    required this.loginVM,
    required this.checkInOutController,
    required DioClient dioClient,
  }) : _dioClient = dioClient {
    _service = FaceVerificationService(dioClient: dioClient);
  }

  void updateDependencies({
    LoginViewModel? loginVM,
    CheckInOutCardController? checkInOutController,
    DioClient? dioClient,
  }) {
    if (loginVM != null) this.loginVM = loginVM;
    if (checkInOutController != null)
      this.checkInOutController = checkInOutController;
    if (dioClient != null)
      _service = FaceVerificationService(dioClient: dioClient);
    notifyListeners();
  }

  bool get isDisposed => _disposed;

  /// ✅ Check if current camera supports flash
  bool get isFlashSupported {
    if (cameraController == null) return false;
    return cameraController!.description.lensDirection !=
        CameraLensDirection.front;
  }

  Future<void> loadAvailableCameras() async {
    if (_disposed) return;
    try {
      cameras = await availableCameras();
    } catch (e) {
      cameras = [];
      debugPrint("Failed to load cameras: $e");
    }
  }

  Future<void> initCameraSafe({bool front = true}) async {
    if (_disposed || _isInitInProgress) return;
    _isInitInProgress = true;

    try {
      if (cameras == null || cameras!.isEmpty) await loadAvailableCameras();
      if (cameras == null || cameras!.isEmpty) return;

      await cameraController?.dispose();
      cameraController = null;
      await Future.delayed(const Duration(milliseconds: 200));

      CameraDescription camera =
          front
              ? cameras!.firstWhere(
                (c) => c.lensDirection == CameraLensDirection.front,
                orElse: () => cameras!.first,
              )
              : cameras!.first;

      selectedCameraIndex = cameras!.indexOf(camera);

      cameraController = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: false,
      );

      await cameraController!.initialize();
      isFlashOn = false; // Reset flash when camera changes
      if (!_disposed) notifyListeners();
    } catch (e, s) {
      debugPrint("Camera init error: $e\n$s");
    } finally {
      _isInitInProgress = false;
    }
  }

  Future<void> switchCamera() async {
    if (_isInitInProgress || cameras == null || cameras!.length < 2) return;
    final nextIndex = (selectedCameraIndex + 1) % cameras!.length;
    final front =
        cameras![nextIndex].lensDirection == CameraLensDirection.front;
    await initCameraSafe(front: front);
  }

  Future<void> toggleFlash() async {
    if (_disposed || cameraController == null) return;

    if (!isFlashSupported) {
      isFlashOn = false;
      notifyListeners();
      debugPrint("Flash not supported on this camera");
      return;
    }

    try {
      isFlashOn = !isFlashOn;
      await cameraController!.setFlashMode(
        isFlashOn ? FlashMode.torch : FlashMode.off,
      );
      if (!_disposed) notifyListeners();
    } on CameraException catch (e) {
      isFlashOn = false;
      debugPrint("Flash toggle failed: $e");
      if (!_disposed) notifyListeners();
    }
  }

  Future<File?> captureImage() async {
    if (_isCapturing || cameraController == null || _disposed) return null;

    _isCapturing = true;
    try {
      final XFile xFile = await cameraController!.takePicture();
      File originalFile = File(xFile.path);

      final bytes = await originalFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);

      if (image == null) {
        debugPrint("Failed to decode image from bytes.");
        await originalFile.delete();
        return null;
      }

      final encodedImage = img.encodeJpg(image, quality: 90);
      final String newPath = '${originalFile.path}_corrected.jpg';
      File correctedFile = await File(newPath).writeAsBytes(encodedImage);
      await originalFile.delete();

      return correctedFile;
    } catch (e) {
      debugPrint("Capture error: $e");
      return null;
    } finally {
      _isCapturing = false;
    }
  }

  Future<FaceVerificationResult> punchWithFace(
    File imageFile,
    bool isCheckIn,
  ) async {
    if (_disposed)
      return FaceVerificationResult(success: false, message: "Disposed");

    if (loginVM.userId == null) {
      isLoading = false;
      notifyListeners();
      return FaceVerificationResult(
        success: false,
        message: "User session error: User ID missing. Please re-login.",
      );
    }

    isLoading = true;
    notifyListeners();

    FaceVerificationResult result;

    try {
      await checkInOutController.getLocation();

      final token = await loginVM.getValidAccessToken();
      if (token == null) {
        result = FaceVerificationResult(
          success: false,
          message: "Session expired. Please login again.",
        );
      } else {
        result =
            isCheckIn
                ? await _service.punchInWithFace(
                  imageFile: imageFile,
                  userId: loginVM.userId!,
                  latitude: checkInOutController.latitude,
                  longitude: checkInOutController.longitude,
                )
                : await _service.punchOutWithFace(
                  imageFile: imageFile,
                  userId: loginVM.userId!,
                  latitude: checkInOutController.latitude,
                  longitude: checkInOutController.longitude,
                );
      }

      if (result.success && !_disposed) {
        await checkInOutController.loadAttendance();
      }

      return result;
    } catch (e) {
      return FaceVerificationResult(success: false, message: e.toString());
    } finally {
      if (imageFile.path.endsWith('_corrected.jpg')) {
        try {
          await imageFile.delete();
        } catch (e) {
          debugPrint("Failed to delete temp corrected file: $e");
        }
      }

      if (!_disposed) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> disposeCamera() async {
    if (_disposed) return;
    await cameraController?.dispose();
    cameraController = null;
  }

  @override
  void dispose() {
    _disposed = true;
    cameraController?.dispose();
    cameraController = null;
    super.dispose();
  }
}
