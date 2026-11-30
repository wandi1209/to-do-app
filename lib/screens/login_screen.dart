import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/auth/auth_bloc.dart';
import '../theme.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<AuthBloc, AuthState>(
        listenWhen: (previous, current) =>
            previous.errorMessage != current.errorMessage &&
            current.errorMessage != null,
        listener: (context, state) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        },
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Spacer(flex: 3),
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: AppColors.ink,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    size: 24,
                    color: AppColors.paper,
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'To-Do',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -1.2,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'A quiet place for the things\nyou have to get done.',
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: AppColors.graphite,
                  ),
                ),
                const Spacer(flex: 4),
                BlocBuilder<AuthBloc, AuthState>(
                  buildWhen: (p, c) => p.isSigningIn != c.isSigningIn,
                  builder: (context, state) {
                    if (state.isSigningIn) {
                      return const SizedBox(
                        height: 56,
                        child: Center(
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      );
                    }
                    return SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => context
                            .read<AuthBloc>()
                            .add(const AuthGoogleSignInRequested()),
                        child: const Text('Continue with Google'),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
