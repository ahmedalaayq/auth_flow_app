import 'package:auth_flow_app/core/di/injection_container.dart';
import 'package:auth_flow_app/features/auth/presentation/bloc/email_auth/email_auth_bloc.dart';
import 'package:auth_flow_app/features/auth/presentation/bloc/social_auth/social_auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'widgets/login_view_body.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<EmailAuthBloc>()),
        BlocProvider(create: (_) => sl<SocialAuthBloc>()),
      ],
      child:  Scaffold(
        backgroundColor: theme.colorScheme.surface,
        body: const LoginViewBody(),
      ),
    );
  }
}
