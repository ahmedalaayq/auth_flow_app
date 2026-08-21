import 'package:auth_flow_app/features/auth/data/models/user_model.dart';

abstract class EmailAuthDataSource {
  Future<UserModel> signUpWithEmail({
    required String email,
    required String password,
    String? name,
  });

  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  });


   Future<void> sendResetPassword({required String email});

  Future<UserModel> verifyPasswordResetOtp({required String email,required String otp});

  Future<void> updatePassword({required String newPassword});

  Future<void> sendMagicLink({required String email});
}