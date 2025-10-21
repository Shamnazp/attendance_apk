///////////////////////////////////////////////////////////////////////////////////////////////////
// import 'package:dio/dio.dart';
// import 'package:ziya_attendence_app/Authentication/view_models/login_viewmodel.dart';
// import 'package:ziya_attendence_app/Constants/api_endpoints.dart';
// import 'package:ziya_attendence_app/Api_service/token_utils/token_expiry_handler.dart';

// class DioClient {
//   LoginViewModel? _loginVM;
//   late final Dio dio;

//   DioClient({LoginViewModel? loginVM}) {
//     _loginVM = loginVM;

//     dio = Dio(
//       BaseOptions(
//         baseUrl: ApiEndpoints.baseUrl,
//         connectTimeout: const Duration(seconds: 30),
//         receiveTimeout: const Duration(seconds: 30),
//       ),
//     );

//     dio.interceptors.add(
//       InterceptorsWrapper(
//         onRequest: (options, handler) async {
//           // Attach token except for login & refresh-token endpoints
//           if (_loginVM != null &&
//               !options.path.contains("login") &&
//               !options.path.contains("refresh-token")) {
//             final token = await _loginVM!.getValidAccessToken();
//             if (token != null && token.isNotEmpty) {
//               options.headers["Authorization"] = "Bearer $token";
//             }
//           }
//           handler.next(options);
//         },
//         onError: (err, handler) async {
//           // Handle 401 errors except login & refresh-token endpoints
//           if (err.response?.statusCode == 401 &&
//               _loginVM != null &&
//               !err.requestOptions.path.contains("login") &&
//               !err.requestOptions.path.contains("refresh-token")) {
//             try {
//               // Attempt to refresh token
//               final newToken = await _loginVM!.getValidAccessToken();

//               if (newToken != null && newToken.isNotEmpty) {
//                 // Retry the original request with new token
//                 final opts = err.requestOptions;
//                 opts.headers["Authorization"] = "Bearer $newToken";
//                 final cloneReq = await dio.fetch(opts);
//                 return handler.resolve(cloneReq);
//               } else {
//                 // Token refresh failed => show session expired dialog
//                 TokenExpiryHandler.handleTokenExpired();
//                 return handler.reject(err);
//               }
//             } catch (e) {
//               // Any exception during token refresh => show session expired dialog
//               TokenExpiryHandler.handleTokenExpired();
//               return handler.reject(err);
//             }
//           }

//           handler.next(err);
//         },
//       ),
//     );
//   }

//   void updateLoginVM(LoginViewModel loginVM) {
//     _loginVM = loginVM;
//   }
// }
///////////////////////////////////////////////////////////////////////////////////////////////////
import 'package:dio/dio.dart';
import 'package:ziya_attendence_app/Authentication/view_models/login_viewmodel.dart';
import 'package:ziya_attendence_app/Constants/api_endpoints.dart';
import 'package:ziya_attendence_app/Api_service/token_utils/token_expiry_handler.dart';

class DioClient {
  LoginViewModel? _loginVM;
  late final Dio dio;

  DioClient({LoginViewModel? loginVM}) {
    _loginVM = loginVM;

    dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Attach token except for login & refresh-token endpoints
          if (_loginVM != null &&
              !options.path.contains("login") &&
              !options.path.contains("refresh-token")) {
            final token = await _loginVM!.getValidAccessToken();
            if (token != null && token.isNotEmpty) {
              options.headers["Authorization"] = "Bearer $token";

              // Print the token being used
              print(
                "🔐 Using access token for: ${options.path}, token: $token",
              );
            }
          }
          handler.next(options);
        },
        onError: (err, handler) async {
          final path = err.requestOptions.path;

          if (err.response?.statusCode == 401 &&
              (_loginVM != null) &&
              (path.contains(
                    ApiEndpoints.faceVerify.replaceFirst(RegExp(r'^/'), ''),
                  ) ||
                  path.contains(
                    ApiEndpoints.faceLogout.replaceFirst(RegExp(r'^/'), ''),
                  ))) {
            return handler.next(err);
          }

          // Handle 401 errors except login & refresh-token endpoints
          if (err.response?.statusCode == 401 &&
              _loginVM != null &&
              !path.contains("login") &&
              !path.contains("refresh-token")) {
            try {
              // Attempt to refresh token
              final newToken = await _loginVM!.getValidAccessToken();

              if (newToken != null && newToken.isNotEmpty) {
                // Retry the original request with new token
                final opts = err.requestOptions;
                opts.headers["Authorization"] = "Bearer $newToken";
                print(
                  '🔄 DioClient: Token refreshed successfully. Retrying request: ${opts.path}',
                );
                final cloneReq = await dio.fetch(opts);
                return handler.resolve(cloneReq);
              } else {
                // Token refresh failed or returned empty token => show session expired dialog
                print(
                  '🚨 DioClient: Token refresh failed (returned null/empty). Calling handler for path: $path',
                );
                if (_loginVM != null) {
                  // ✅ Keep await here to block interceptor until user interacts with the dialog
                  await TokenExpiryHandler.handleTokenExpired(_loginVM!);
                }
                // Reject the request after dialog interaction/navigation completes
                return handler.reject(err);
              }
            } catch (e) {
              // Any exception during token refresh => show session expired dialog
              print(
                '🚨 DioClient: Token refresh threw exception: $e. Calling handler for path: $path',
              );
              // ✅ Keep await here
              if (_loginVM != null) {
                await TokenExpiryHandler.handleTokenExpired(_loginVM!);
              }
              // Reject the request after dialog interaction/navigation completes
              return handler.reject(err);
            }
          }

          handler.next(err);
        },
      ),
    );
  }

  void updateLoginVM(LoginViewModel loginVM) {
    _loginVM = loginVM;
  }
}
