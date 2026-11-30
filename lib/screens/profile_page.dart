import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/auth/auth_bloc.dart';
import '../blocs/todo/todo_bloc.dart';
import '../models/task_status.dart';
import '../theme.dart';
import '../blocs/category/category_bloc.dart';
import '../blocs/settings/settings_cubit.dart';
import '../models/reminder_settings.dart';
import '../services/reminder_service.dart';
import '../widgets/reminder_settings_sheet.dart';
import 'archive_page.dart';

/// Keeps user avatars inside the black/grey/white palette.
const _greyscale = ColorFilter.matrix(<double>[
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0, 0, 0, 1, 0,
]);

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthBloc bloc) => bloc.state.user);
    final photoUrl = user?.photoURL;
    final name = user?.displayName ?? 'Signed in';
    final email = user?.email ?? '';

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 24,
        title: const Text('Profile'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
            child: Row(
              children: [
                if (photoUrl != null)
                  ClipOval(
                    child: ColorFiltered(
                      colorFilter: _greyscale,
                      child: Image.network(
                        photoUrl,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const _AvatarFallback(),
                      ),
                    ),
                  )
                else
                  const _AvatarFallback(),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.2,
                        ),
                      ),
                      if (email.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          email,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.graphite,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 24, 24, 12),
            child: Text(
              'BREAKDOWN',
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w500,
                color: AppColors.ash,
              ),
            ),
          ),
          BlocBuilder<TodoBloc, TodoState>(
            buildWhen: (p, c) => p.todos != c.todos,
            builder: (context, state) => Column(
              children: [
                for (final status in TaskStatus.board)
                  _CountRow(
                    label: status.label,
                    count: state.totalCountOf(status),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Divider(),
          // Archive has no tab on the board; this is the way in and out.
          BlocBuilder<TodoBloc, TodoState>(
            buildWhen: (p, c) =>
                p.totalCountOf(TaskStatus.archived) !=
                c.totalCountOf(TaskStatus.archived),
            builder: (context, state) => ListTile(
              leading: const Icon(
                Icons.inventory_2_outlined,
                size: 20,
                color: AppColors.graphite,
              ),
              title: const Text('Archive'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${state.totalCountOf(TaskStatus.archived)}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.graphite,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: AppColors.ash,
                  ),
                ],
              ),
              onTap: () => _openArchive(context),
            ),
          ),
          const Divider(),
          // Says plainly whether reminders are actually armed; without it a
          // denied notification permission is invisible.
          BlocBuilder<SettingsCubit, ReminderSettings>(
            builder: (context, settings) => ValueListenableBuilder<int>(
              valueListenable: context.read<ReminderService>().scheduledCount,
              builder: (context, count, _) => ListTile(
                leading: Icon(
                  settings.enabled
                      ? Icons.notifications_none
                      : Icons.notifications_off_outlined,
                  size: 20,
                  color: AppColors.graphite,
                ),
                title: const Text('Deadline reminders'),
                subtitle: Text(
                  settings.enabled
                      ? '${settings.daysLabel} · ${settings.hourLabel}'
                      : 'Off',
                  style: const TextStyle(fontSize: 12, color: AppColors.ash),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      settings.enabled ? '$count scheduled' : '',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.ash,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.chevron_right,
                      size: 20,
                      color: AppColors.ash,
                    ),
                  ],
                ),
                onTap: () => showReminderSettingsSheet(context),
              ),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(
              Icons.logout,
              size: 20,
              color: AppColors.graphite,
            ),
            title: const Text('Sign out'),
            onTap: () =>
                context.read<AuthBloc>().add(const AuthSignOutRequested()),
          ),
        ],
      ),
    );
  }
}

/// The pushed route sits above the provider that owns TodoBloc, so the bloc
/// is handed across explicitly.
void _openArchive(BuildContext context) {
  // Both: an archived row can still open its category picker.
  final todoBloc = context.read<TodoBloc>();
  final categoryBloc = context.read<CategoryBloc>();
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider<TodoBloc>.value(value: todoBloc),
          BlocProvider<CategoryBloc>.value(value: categoryBloc),
        ],
        child: const ArchivePage(),
      ),
    ),
  );
}

class _AvatarFallback extends StatelessWidget {
  const _AvatarFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: const BoxDecoration(
        color: AppColors.mist,
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.person_outline,
        size: 26,
        color: AppColors.graphite,
      ),
    );
  }
}

class _CountRow extends StatelessWidget {
  const _CountRow({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(fontSize: 15)),
          ),
          Text(
            '$count',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.graphite,
            ),
          ),
        ],
      ),
    );
  }
}
