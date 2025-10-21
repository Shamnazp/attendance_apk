import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ziya_attendence_app/Authentication/view_models/login_viewmodel.dart';
import 'package:ziya_attendence_app/Authentication/views/login_screen.dart'; // Ensure this import is correct

class AppNavigator {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();
}

class TokenExpiryHandler {
  static bool _isHandling = false; // prevent multiple dialogs

  static Future<void> handleTokenExpired(
    LoginViewModel loginVM, {
    BuildContext? context,
  }) async {
    if (_isHandling) return;
    _isHandling = true;
    print(
      '🚨 TokenExpiryHandler: Token expiration detected. Showing dialog...',
    );
    final completer = Completer<void>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = context ?? AppNavigator.navigatorKey.currentContext;

      if (ctx == null) {
        print('🚨 TokenExpiryHandler: Context still null. Cannot show dialog.');
        _isHandling = false;
        completer.completeError('Context not found');
        return;
      }
      // 4. Show the Dialog
      showDialog(
        context: ctx,
        barrierDismissible: false,
        builder:
            (dCtx) => Dialog(
              // Use .w for horizontal padding
              insetPadding: EdgeInsets.symmetric(horizontal: 40.w),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r), // Use .r for radius
              ),
              elevation: 0,
              backgroundColor: Colors.white,
              child: Padding(
                // Use .w and .h for responsive padding
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 'Session Expired' Text - Bold and larger
                    Text(
                      'Session Expired',
                      style: TextStyle(
                        fontSize: 18.sp, // Use .sp for responsive font size
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                      textAlign: TextAlign.left,
                    ),
                    SizedBox(height: 8.h), // Use .h for vertical spacing
                    // Message Text
                    Text(
                      'Your session has expired. Please \nlogin again.',
                      style: TextStyle(
                        fontSize: 15.sp, // Use .sp for responsive font size
                        color: Colors.black54,
                      ),
                      textAlign: TextAlign.left,
                    ),
                    SizedBox(height: 20.h), // Spacing before the button
                    // Login Again Button
                    Center(
                      child: SizedBox(
                        // Use .w for responsive width
                        width: 150.w,
                        child: ElevatedButton(
                          // ✅ REVISED: The full logout/navigation logic is here
                          onPressed: () async {
                            Navigator.of(dCtx).pop(); // Dismiss the dialog

                            // 1. Force the logout/state clearing
                            print('🚨 TokenExpiryHandler: Executing logout...');
                            await loginVM.logout();

                            // 2. Navigate to the Login Page, removing all previous routes
                            AppNavigator.navigatorKey.currentState
                                ?.pushAndRemoveUntil(
                                  MaterialPageRoute(
                                    builder: (_) => const LoginPage(),
                                  ),
                                  (route) => false,
                                );

                            _isHandling = false;
                            completer
                                .complete(); // Unblock the DioClient interceptor
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromRGBO(
                              239,
                              83,
                              80,
                              1,
                            ),
                            // Use .h for vertical padding
                            padding: EdgeInsets.symmetric(vertical: 10.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                6.r,
                              ), // Use .r for radius
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            'Login Again',
                            style: TextStyle(
                              fontSize:
                                  14.sp, // Use .sp for responsive font size
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ).then((_) {
        // Handle case where dialog might be dismissed externally (though barrierDismissible is false)
        if (!completer.isCompleted) {
          _isHandling = false;
          completer.completeError('Dialog dismissed unexpectedly');
        }
      });
    });

    // Await the completer, blocking the DioClient interceptor until the user interacts.
    return completer.future.catchError((_) {
      // Suppress error if context was null or dialog dismissed unexpectedly
    });
  }
}
