import 'package:auth_flow_app/core/network/supabase/auth_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthClientImpl implements AuthClient {
  AuthClientImpl({required GoTrueClient goTrueClient})
    : _goTrueClient = goTrueClient;

  final GoTrueClient _goTrueClient;

  @override
  Future<AuthResponse> signUp({
    String? email,
    required String password,
    String name = '',
    String? phoneNumber,
  }) async {
    return _goTrueClient.signUp(
      email: email,
      password: password,
      phone: phoneNumber,
      data: {'name': name, 'phoneNumber': phoneNumber},
    );
  }

  @override
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return _goTrueClient.signInWithPassword(email: email, password: password);
  }

  @override
  Future<void> signOut() async {
    await _goTrueClient.signOut();
  }

  @override
  Future<void> sendResetPassword({required String email}) async {
    return await _goTrueClient.resetPasswordForEmail(email);
  }

  @override
  Future<void> updatePassword({required String newPassword}) async {
    await _goTrueClient.updateUser(UserAttributes(password: newPassword));
  }

  @override
  Future<AuthResponse> verifyPasswordResetOtp({
    required String email,
    required String otp,
  }) async {
    return await _goTrueClient.verifyOTP(
      type: OtpType.recovery,
      email: email,
      token: otp,
    );
  }

  @override
  Future<AuthResponse> signInWithIdToken({
    required OAuthProvider provider,
    required String idToken,
    required String nonce,
  }) async {
    return await _goTrueClient.signInWithIdToken(
      provider: provider,
      idToken: idToken,
      nonce: nonce,
    );
  }
}
