part of 'reset_password_bloc.dart';

sealed class ResetPasswordState extends Equatable {
  const ResetPasswordState();

  @override
  List<Object?> get props => [];
}

final class ResetPasswordInitial extends ResetPasswordState {
  const ResetPasswordInitial();
}

final class ResetPasswordLoading extends ResetPasswordState {
  const ResetPasswordLoading();
}

final class ResetPasswordOtpSent extends ResetPasswordState {
  const ResetPasswordOtpSent({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}

final class ResetPasswordOtpVerified extends ResetPasswordState {
  const ResetPasswordOtpVerified();
}

final class PasswordUpdated extends ResetPasswordState {
  final String message;

  const PasswordUpdated({required this.message});
}

final class ResetPasswordError extends ResetPasswordState {
  const ResetPasswordError({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
