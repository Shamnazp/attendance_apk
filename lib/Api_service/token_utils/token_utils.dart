import 'package:jwt_decode/jwt_decode.dart';

extension TokenUtils on String {
  /// ✅ Check if the token is expired or invalid
  bool get isExpired {
    try {
      return Jwt.isExpired(this);
    } catch (_) {
      return true;
    }
  }

  /// ✅ Get the expiry date safely
  DateTime? get expiryDate {
    try {
      return Jwt.getExpiryDate(this);
    } catch (_) {
      return null;
    }
  }

  /// ✅ Optional: get userId or email from token payload
  Map<String, dynamic>? get decodedPayload {
    try {
      return Jwt.parseJwt(this);
    } catch (_) {
      return null;
    }
  }
}
