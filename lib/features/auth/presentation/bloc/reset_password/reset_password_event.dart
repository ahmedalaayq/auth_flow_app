part of 'reset_password_bloc.dart';

sealed class ResetPasswordEvent extends Equatable {
  const ResetPasswordEvent();
}

final class SendResetPasswordEvent extends ResetPasswordEvent {
  const SendResetPasswordEvent({required this.email});
  final String email;


  @override
  List<Object?> get props => [email];
}

final class VerifyPasswordResetOtpEvent extends ResetPasswordEvent {
  const VerifyPasswordResetOtpEvent({required this.email, required this.otp});

  final String email;
  final String otp;

  @override
  List<Object?> get props => [email, otp];
}

final class UpdatePasswordEvent extends ResetPasswordEvent {
  const UpdatePasswordEvent({required this.newPassword});

  final String newPassword;

  @override
  List<Object?> get props => [newPassword];
}
