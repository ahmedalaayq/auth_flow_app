import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/email_auth_repository.dart';
part 'reset_password_state.dart';
part 'reset_password_event.dart';

class ResetPasswordBloc extends Bloc<ResetPasswordEvent, ResetPasswordState> {
  ResetPasswordBloc({required EmailAuthRepository emailAuthRepository})
    : _emailAuthRepository = emailAuthRepository,
      super(const ResetPasswordInitial()) {
    on<SendResetPasswordEvent>(_sendResetPassword);
    on<VerifyPasswordResetOtpEvent>(_verifyPasswordResetOtp);
    on<UpdatePasswordEvent>(_updatePassword);
  }

  final EmailAuthRepository _emailAuthRepository;

  Future<void> _sendResetPassword(
    SendResetPasswordEvent event,
    Emitter<ResetPasswordState> emit,
  ) async {
    emit(const ResetPasswordLoading());

    final result = await _emailAuthRepository.sendResetPassword(
      email: event.email,
    );

    result.fold(
      (failure) {
        emit(ResetPasswordError(message: failure.message));
      },
      (success) {
        emit(
          ResetPasswordOtpSent(message: 'Reset Code Send to : ${event.email}'),
        );
      },
    );
  }

  FutureOr<void> _verifyPasswordResetOtp(
    VerifyPasswordResetOtpEvent event,
    Emitter<ResetPasswordState> emit,
  ) async {
    emit(const ResetPasswordLoading());
    final response = await _emailAuthRepository.verifyPasswordResetOtp(
      email: event.email,
      otp: event.otp,
    );
    response.fold(
      (failure) {
        emit(ResetPasswordError(message: failure.message));
      },
      ((success) {
        emit(const ResetPasswordOtpVerified());
      }),
    );
  }

  FutureOr<void> _updatePassword(
    UpdatePasswordEvent event,
    Emitter<ResetPasswordState> emit,
  ) async {
    emit(const ResetPasswordLoading());
    final response = await _emailAuthRepository.updatePassword(
      newPassword: event.newPassword,
    );
    response.fold(
      (failure) {
        emit(ResetPasswordError(message: failure.message));
      },
      ((success) {
        emit(const PasswordUpdated(message: 'Password Updated Successfully'));
      }),
    );
  }
}
