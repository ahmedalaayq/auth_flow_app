import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:pinput/pinput.dart';

import '../bloc/reset_password/reset_password_bloc.dart';

enum ResetPasswordSteps {
  email,
  otp,
  changePassword,
}

class ResetPasswordView extends StatefulWidget {
  const ResetPasswordView({super.key});

  @override
  State<ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<ResetPasswordView> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _pageController = PageController();

  ResetPasswordSteps _currentStep = ResetPasswordSteps.email;

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _pageController.dispose();

    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Navigation
  // ---------------------------------------------------------------------------

  void _goToStep(ResetPasswordSteps step) {
    setState(() {
      _currentStep = step;
    });

    _pageController.animateToPage(
      step.index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _goBack() {
    if (_currentStep == ResetPasswordSteps.email) {
      Navigator.pop(context);
      return;
    }

    final previousStep = ResetPasswordSteps.values[
    _currentStep.index - 1
    ];

    _goToStep(previousStep);
  }

  // ---------------------------------------------------------------------------
  // Email
  // ---------------------------------------------------------------------------

  void _sendResetMail() {
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();

    context.read<ResetPasswordBloc>().add(
      SendResetPasswordEvent(
        email: email,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // OTP
  // ---------------------------------------------------------------------------

  void _verifyOtp() {
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();
    final otp = _otpController.text.trim();

    context.read<ResetPasswordBloc>().add(
      VerifyPasswordResetOtpEvent(
        email: email,
        otp: otp,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Change Password
  // ---------------------------------------------------------------------------

  void _updatePassword() {
    if (!_formKey.currentState!.validate()) return;

    final password = _passwordController.text;

    context.read<ResetPasswordBloc>().add(
      UpdatePasswordEvent(
        newPassword: password,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Validation
  // ---------------------------------------------------------------------------

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email';
    }

    final emailRegex = RegExp(
      r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$',
    );

    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email';
    }

    return null;
  }

  String? _validateOtp(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter the verification code';
    }

    if (value.trim().length != 6) {
      return 'OTP must be 6 digits';
    }

    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your new password';
    }

    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }

    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }

    if (value != _passwordController.text) {
      return 'Passwords do not match';
    }

    return null;
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocListener<ResetPasswordBloc, ResetPasswordState>(
      listener: (context, state) {
        if (state is ResetPasswordOtpSent) {
          _otpController.clear();

          _goToStep(
            ResetPasswordSteps.otp,
          );

          _showSnackBar(
            state.message,
          );
        }

        if (state is ResetPasswordOtpVerified) {
          _goToStep(
            ResetPasswordSteps.changePassword,
          );
        }

        if (state is PasswordUpdated) {
          _showSnackBar(
            'Password updated successfully',
          );

          Navigator.pop(context);
        }

        if (state is ResetPasswordError) {
          _showSnackBar(
            state.message,
            isError: true,
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,

        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(theme),

              Expanded(
                child: Form(
                  key: _formKey,
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildEmailStep(theme),
                      _buildOtpStep(theme),
                      _buildChangePasswordStep(theme),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        bottomNavigationBar: _buildBottomButton(theme),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Header
  // ---------------------------------------------------------------------------

  Widget _buildHeader(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        24,
        16,
        24,
        0,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: _goBack,
            style: IconButton.styleFrom(
              backgroundColor: Colors.grey.shade100,
              padding: const EdgeInsets.all(12),
            ),
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 18,
            ),
          ),

          const Spacer(),

          _buildStepIndicator(theme),
        ],
      ),
    );
  }

  Widget _buildStepIndicator(ThemeData theme) {
    return Row(
      children: List.generate(
        ResetPasswordSteps.values.length,
            (index) {
          final isActive = index == _currentStep.index;
          final isCompleted = index < _currentStep.index;

          return AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.only(left: 6),
            width: isActive ? 24 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: isActive || isCompleted
                  ? theme.colorScheme.primary
                  : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(10),
            ),
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Email Step
  // ---------------------------------------------------------------------------

  Widget _buildEmailStep(ThemeData theme) {
    return _buildStepContent(
      theme: theme,
      icon: Icons.lock_reset_rounded,
      title: 'Reset Password',
      description:
      'Enter your email address and we’ll send you '
          'a verification code to reset your password.',
      child: TextFormField(
        autocorrect: false,
        controller: _emailController,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.done,
        validator: _validateEmail,
        onFieldSubmitted: (_) => _sendResetMail(),
        decoration: _inputDecoration(
          theme: theme,
          hintText: 'Enter your email',
          icon: Icons.email_outlined,
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // OTP Step
  // ---------------------------------------------------------------------------
  Widget _buildOtpStep(ThemeData theme) {
    final defaultPinTheme = PinTheme(
      width: 52,
      height: 58,
      textStyle: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyWith(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.primary,
          width: 1.5,
        ),
      ),
    );

    final submittedPinTheme = defaultPinTheme.copyWith(
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withOpacity(.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.primary,
        ),
      ),
    );

    return _buildStepContent(
      theme: theme,
      icon: Icons.verified_user_outlined,
      title: 'Verify Email',
      description:
      'We sent a verification code to '
          '${_emailController.text.trim()}. '
          'Enter the code below to continue.',
      child: Pinput(
        controller: _otpController,
        length: 6,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        defaultPinTheme: defaultPinTheme,
        focusedPinTheme: focusedPinTheme,
        submittedPinTheme: submittedPinTheme,
        showCursor: true,
        autofocus: true,
        onCompleted: (_) {
          _verifyOtp();
        },
      ),
    );
  }
  // ---------------------------------------------------------------------------
  // Change Password Step
  // ---------------------------------------------------------------------------

  Widget _buildChangePasswordStep(ThemeData theme) {
    return _buildStepContent(
      theme: theme,
      icon: Icons.password_rounded,
      title: 'Create New Password',
      description:
      'Create a strong new password for your account.',
      child: Column(
        children: [
          TextFormField(
            controller: _passwordController,
            obscureText: true,
            textInputAction: TextInputAction.next,
            validator: _validatePassword,
            decoration: _inputDecoration(
              theme: theme,
              hintText: 'New password',
              icon: Icons.lock_outline_rounded,
            ),
          ),

          const SizedBox(height: 16),

          TextFormField(
            controller: _confirmPasswordController,
            obscureText: true,
            textInputAction: TextInputAction.done,
            validator: _validateConfirmPassword,
            onFieldSubmitted: (_) => _updatePassword(),
            decoration: _inputDecoration(
              theme: theme,
              hintText: 'Confirm new password',
              icon: Icons.lock_outline_rounded,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Step Content
  // ---------------------------------------------------------------------------

  Widget _buildStepContent({
    required ThemeData theme,
    required IconData icon,
    required String title,
    required String description,
    required Widget child,
  }) {
    return SingleChildScrollView(
      keyboardDismissBehavior:
      ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(
        24,
        40,
        24,
        30,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(.1),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              icon,
              size: 32,
              color: theme.colorScheme.primary,
            ),
          ),

          const SizedBox(height: 28),

          Text(
            title,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -.5,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            description,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade600,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 36),

          child,
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Input Decoration
  // ---------------------------------------------------------------------------

  InputDecoration _inputDecoration({
    required ThemeData theme,
    required String hintText,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hintText,
      prefixIcon: Icon(
        icon,
        size: 21,
      ),
      filled: true,
      fillColor: Colors.grey.shade50,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 17,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: Colors.grey.shade200,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: Colors.grey.shade200,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: theme.colorScheme.primary,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Colors.red,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Colors.red,
          width: 1.5,
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Bottom Button
  // ---------------------------------------------------------------------------

  Widget _buildBottomButton(ThemeData theme) {
    return AnimatedPadding(
      duration: const Duration(milliseconds: 200),
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            16,
            12,
            16,
            16,
          ),
          color: Colors.white,
          child: SizedBox(
            width: double.infinity,
            height: 55,
            child: BlocBuilder<ResetPasswordBloc, ResetPasswordState>(
              builder: (context, state) {
                final isLoading =
                state is ResetPasswordLoading;

                return ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : _handleContinue,
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor:
                    theme.colorScheme.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                    theme.colorScheme.primary.withOpacity(.6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: isLoading
                      ? LoadingAnimationWidget.staggeredDotsWave(
                    color: Colors.white,
                    size: 22,
                  )
                      : Text(
                    _buttonText,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Continue Handler
  // ---------------------------------------------------------------------------

  void _handleContinue() {
    switch (_currentStep) {
      case ResetPasswordSteps.email:
        _sendResetMail();
        break;

      case ResetPasswordSteps.otp:
        _verifyOtp();
        break;

      case ResetPasswordSteps.changePassword:
        _updatePassword();
        break;
    }
  }

  String get _buttonText {
    switch (_currentStep) {
      case ResetPasswordSteps.email:
        return 'Send Reset Mail';

      case ResetPasswordSteps.otp:
        return 'Verify Code';

      case ResetPasswordSteps.changePassword:
        return 'Update Password';
    }
  }

  // ---------------------------------------------------------------------------
  // SnackBar
  // ---------------------------------------------------------------------------

  void _showSnackBar(
      String message, {
        bool isError = false,
      }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          backgroundColor: isError ? Colors.red : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }
}