import 'package:auth_flow_app/core/error/failures.dart';
import 'package:auth_flow_app/features/auth/domain/entities/user_entity.dart';
import 'package:dartz/dartz.dart';

abstract class EmailAuthRepository {
  Future<Either<Failure, UserEntity>> signUpWithEmail({
    required AuthParam param,
  });

  Future<Either<Failure, UserEntity>> signInWithEmail({
    required String email,
    required String password,
  });

  Future<Either<Failure, void>> verifyEmail({required String token});

  Future<Either<Failure, void>> sendMagicLink({required String email});

  Future<Either<Failure, void>> sendResetPassword({required String email});

  Future<Either<Failure, UserEntity>> verifyPasswordResetOtp({
    required String email,
    required String otp,
  });

  Future<Either<Failure, void>> updatePassword({required String newPassword});
}

class AuthParam {
  final String name;
  final String email;
  final String password;
  final String? phone;

  AuthParam({
    required this.email,
    required this.name,
    required this.password,
    this.phone,
  });
}
