import 'package:auth_flow_app/core/error/exceptions.dart';
import 'package:auth_flow_app/core/network/supabase/auth_client.dart';
import 'package:auth_flow_app/features/auth/data/datasources/email_auth_datasource.dart';
import 'package:auth_flow_app/features/auth/data/models/user_model.dart';

class EmailAuthDataSourceImpl implements EmailAuthDataSource {
  final AuthClient _authClient;

  EmailAuthDataSourceImpl({required AuthClient authClient})
    : _authClient = authClient;

  @override
  Future<UserModel> signUpWithEmail({
    required String email,
    required String password,
    String? name,
  }) async {
    try {
      final response = await _authClient.signUp(
        email: email,
        password: password,
        name: name ?? '',
      );
      if (response.user == null) {
        throw AuthException('Signup Failed - No User Found');
      }
      return UserModel.fromUser(response.user!);
    } on AuthException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to sign up: ${e.toString()}');
    }
  }

  @override
  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _authClient.signIn(
        email: email,
        password: password,
      );
      return UserModel.fromUser(response.user!);
    } on AuthException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to sign in: ${e.toString()}');
    }
  }

  @override
  Future<void> sendResetPassword({required String email}) async {
    try {
      await _authClient.sendResetPassword(email: email);
    } on AuthException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to reset password: ${e.toString()}');
    }
  }

  @override
  Future<UserModel> verifyPasswordResetOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final response = await _authClient.verifyPasswordResetOtp(
        email: email,
        otp: otp,
      );
      if (response.user == null) {
        throw AuthException('Invalid Otp or Expire');
      }
      return UserModel.fromUser(response.user!);
    } on AuthException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to verify Otp: ${e.toString()}');
    }
  }

  @override
  Future<void> sendMagicLink({required String email}) async {
    try {
      // TODO: Implement sendMagicLink
      throw UnimplementedError('sendMagicLink not implemented yet');
    } on AuthException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to send magic link: ${e.toString()}');
    }
  }

  @override
  Future<void> updatePassword({required String newPassword}) async {
    try {
      await _authClient.updatePassword(
        newPassword: newPassword,
      );
    } on AuthException {
      rethrow;
    }catch(e){
      throw ServerException('Failed to Update Password: ${e.toString()}');
    }
  }
}
