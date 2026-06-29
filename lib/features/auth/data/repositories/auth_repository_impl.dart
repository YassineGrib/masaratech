import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  @override
  Future<bool> login(String username, String password) async {
    // محاكاة عملية تسجيل الدخول
    await Future.delayed(const Duration(seconds: 1));
    return true;
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<bool> checkAuthStatus() async {
    return false;
  }
}
