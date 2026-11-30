import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'blocs/auth/auth_bloc.dart';
import 'blocs/category/category_bloc.dart';
import 'blocs/settings/settings_cubit.dart';
import 'blocs/todo/todo_bloc.dart';
import 'repositories/auth_repository.dart';
import 'repositories/category_repository.dart';
import 'repositories/settings_repository.dart';
import 'repositories/todo_repository.dart';
import 'services/reminder_service.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'theme.dart';

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => AuthRepository()),
        RepositoryProvider(create: (_) => TodoRepository()),
        RepositoryProvider(create: (_) => CategoryRepository()),
        RepositoryProvider(create: (_) => SettingsRepository()),
        RepositoryProvider(create: (_) => ReminderService()),
      ],
      child: BlocProvider(
        create: (context) =>
            AuthBloc(authRepository: context.read<AuthRepository>()),
        child: MaterialApp(
          title: 'To-Do',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(),
          home: const _AuthGate(),
        ),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (p, c) => p.status != c.status || p.user?.uid != c.user?.uid,
      builder: (context, state) {
        switch (state.status) {
          case AuthStatus.unknown:
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          case AuthStatus.unauthenticated:
            return const LoginScreen();
          case AuthStatus.authenticated:
            final uid = state.user!.uid;
            // Keyed by uid so switching accounts rebuilds a fresh TodoBloc.
            return MultiBlocProvider(
              key: ValueKey(uid),
              providers: [
                BlocProvider<TodoBloc>(
                  create: (context) => TodoBloc(
                    todoRepository: context.read<TodoRepository>(),
                    uid: uid,
                  )..add(TodoSubscriptionRequested(uid)),
                ),
                BlocProvider<CategoryBloc>(
                  create: (context) => CategoryBloc(
                    categoryRepository: context.read<CategoryRepository>(),
                    uid: uid,
                  )..add(CategorySubscriptionRequested(uid)),
                ),
                BlocProvider<SettingsCubit>(
                  create: (context) => SettingsCubit(
                    settingsRepository: context.read<SettingsRepository>(),
                    uid: uid,
                  ),
                ),
              ],
              child: const HomeShell(),
            );
        }
      },
    );
  }
}
