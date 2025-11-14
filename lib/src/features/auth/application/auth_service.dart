import 'package:prepaid/src/features/auth/domain/auth_models.dart';

abstract class AuthInterface {
  Future<AuthData> restore();

  /// Login with the merchantId and password, only for web
  Future<AuthData> login({
    required String merchantId,
    required String password,
  });

  // Logout the user, only for web
  Future<AuthData> logout();
}
