import 'package:supabase_flutter/supabase_flutter.dart';

abstract class AuthClient {
  Future<AuthResponse> signUp({
    String? email,
    required String password,
    String name = '',
    String? phoneNumber,
  });

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  });

  Future<void> signOut();

  Future<void> sendResetPassword({required String email});

  Future<AuthResponse> verifyPasswordResetOtp({
    required String email,
    required String otp,
  });

  Future<void> updatePassword({required String newPassword});

  Future<AuthResponse> signInWithIdToken(
      {required OAuthProvider provider, required String idToken, required String nonce});
}
