import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/category/category_bloc.dart';
import '../blocs/settings/settings_cubit.dart';
import '../blocs/todo/todo_bloc.dart';
import '../models/reminder_settings.dart';
import '../services/reminder_service.dart';
import '../theme.dart';
import '../widgets/add_task_sheet.dart';
import 'categories_page.dart';
import 'profile_page.dart';
import 'progress_page.dart';
import 'tasks_page.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  Timer? _snackTimer;

  void _showSnack(SnackBar snackBar) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    final controller = messenger.showSnackBar(snackBar);

    // The framework arms its own dismiss timer only inside
    // ScaffoldMessengerState.build, and only when its conditions line up. In
    // this tree they never did: the bar animated in, settled, and stayed on
    // screen indefinitely. Supplying the timer here makes dismissal certain.
    _snackTimer?.cancel();
    _snackTimer = Timer(snackBar.duration, controller.close);
  }

  @override
  void dispose() {
    _snackTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _ReminderSync(
      child: MultiBlocListener(
        listeners: [
          BlocListener<TodoBloc, TodoState>(
            listenWhen: (p, c) => p.feedbackId != c.feedbackId,
            listener: (context, state) {
              switch (state.feedback) {
                case TodoDeleteUndoable(:final todo):
                  _showSnack(
                    SnackBar(
                      content: const Text('Task deleted'),
                      duration: const Duration(seconds: 5),
                      action: SnackBarAction(
                        label: 'UNDO',
                        textColor: AppColors.paper,
                        onPressed: () =>
                            context.read<TodoBloc>().add(TodoRestored(todo)),
                      ),
                    ),
                  );
                case TodoActionFailed(:final message):
                  _showSnack(SnackBar(content: Text(message)));
                case null:
                  break;
              }
            },
          ),
          BlocListener<CategoryBloc, CategoryState>(
            listenWhen: (p, c) => p.actionErrorId != c.actionErrorId,
            listener: (context, state) {
              final message = state.actionError;
              if (message != null) _showSnack(SnackBar(content: Text(message)));
            },
          ),
        ],
        child: Scaffold(
          // IndexedStack, not a swap: each tab keeps its tab position and scroll
          // offset while you are off in another.
          body: IndexedStack(
            index: _index,
            children: [
              const TasksPage(),
              CategoriesPage(
                // Picking a category filters the board and shows it.
                onOpenFiltered: () => setState(() => _index = 0),
              ),
              const ProgressPage(),
              const ProfilePage(),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            // Adding while a category is in view files the task under it;
            // otherwise it lands in the default category.
            onPressed: () => showAddTaskSheet(
              context,
              initialCategory: context.read<TodoBloc>().state.filterCategory ??
                  context.read<CategoryBloc>().state.defaultCategory,
            ),
            tooltip: 'New task',
            child: const Icon(Icons.add, size: 26),
          ),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,
          bottomNavigationBar: BottomAppBar(
            shape: const CircularNotchedRectangle(),
            notchMargin: 8,
            child: Row(
              children: [
                _NavItem(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home,
                  label: 'Home',
                  selected: _index == 0,
                  onTap: () => setState(() => _index = 0),
                ),
                _NavItem(
                  icon: Icons.sell_outlined,
                  activeIcon: Icons.sell,
                  label: 'Category',
                  selected: _index == 1,
                  onTap: () => setState(() => _index = 1),
                ),
                const SizedBox(width: 68),
                _NavItem(
                  icon: Icons.local_fire_department_outlined,
                  activeIcon: Icons.local_fire_department,
                  label: 'Progress',
                  selected: _index == 2,
                  onTap: () => setState(() => _index = 2),
                ),
                _NavItem(
                  icon: Icons.person_outline,
                  activeIcon: Icons.person,
                  label: 'Profile',
                  selected: _index == 3,
                  onTap: () => setState(() => _index = 3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Keeps the scheduled deadline reminders in step with the task list.
class _ReminderSync extends StatefulWidget {
  const _ReminderSync({required this.child});

  final Widget child;

  @override
  State<_ReminderSync> createState() => _ReminderSyncState();
}

class _ReminderSyncState extends State<_ReminderSync> {
  @override
  void initState() {
    super.initState();
    // After the first frame: init() asks for the notification permission, and
    // that dialog needs a visible activity.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final service = context.read<ReminderService>();
      await service.init();
      if (!mounted) return;
      await service.sync(
        context.read<TodoBloc>().state.todos,
        context.read<SettingsCubit>().state,
      );
    });
  }

  void _resync(BuildContext context) {
    context.read<ReminderService>().sync(
          context.read<TodoBloc>().state.todos,
          context.read<SettingsCubit>().state,
        );
  }

  @override
  Widget build(BuildContext context) {
    // Both inputs matter: the task list decides what is scheduled, the
    // settings decide when.
    return MultiBlocListener(
      listeners: [
        BlocListener<TodoBloc, TodoState>(
          listenWhen: (p, c) => p.todos != c.todos,
          listener: (context, _) => _resync(context),
        ),
        BlocListener<SettingsCubit, ReminderSettings>(
          listener: (context, _) => _resync(context),
        ),
      ],
      child: widget.child,
    );
  }
}

class _NavItem extends StatefulWidget {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  void _handleTap() {
    // A nav switch is a selection, not a confirmation — the lighter tick.
    HapticFeedback.selectionClick();
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.selected ? AppColors.ink : AppColors.ash;

    return Expanded(
      child: GestureDetector(
        // No InkWell: its splash is a rectangle as wide as the column, which
        // reads as a smear against the notched bar. The response here is the
        // press itself — the whole item dips, then the pill takes over.
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: _handleTap,
        child: AnimatedScale(
          scale: _pressed ? 0.88 : 1,
          duration: const Duration(milliseconds: 130),
          curve: Curves.easeOut,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: widget.selected ? AppColors.fog : Colors.transparent,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 240),
                    switchInCurve: Curves.easeOutBack,
                    switchOutCurve: Curves.easeIn,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(scale: animation, child: child),
                    ),
                    child: Icon(
                      widget.selected ? widget.activeIcon : widget.icon,
                      // The key is what makes the switch animate at all.
                      key: ValueKey(widget.selected),
                      size: 21,
                      color: color,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOut,
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 0.2,
                    fontWeight:
                        widget.selected ? FontWeight.w600 : FontWeight.w400,
                    color: color,
                  ),
                  child: Text(widget.label),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
