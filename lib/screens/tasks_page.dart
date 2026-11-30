import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../blocs/todo/todo_bloc.dart';
import '../models/task_sorting.dart';
import '../models/task_status.dart';
import '../models/todo.dart';
import '../theme.dart';
import '../widgets/category_filter_sheet.dart';
import '../widgets/todo_list.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage>
    with SingleTickerProviderStateMixin {
  static final _board = TaskStatus.board;

  /// Due is a lens over the same tasks, not a status, so it sits ahead of the
  /// board columns. The opening tab is still To Do.
  late final TabController _tabs = TabController(
    length: _board.length + 1,
    vsync: this,
    initialIndex: 1 + _board.indexOf(TaskStatus.todo),
  );

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 24,
        title: const _TasksTitle(),
        actions: [
          BlocBuilder<TodoBloc, TodoState>(
            buildWhen: (p, c) => p.filterCategory != c.filterCategory,
            builder: (context, state) {
              final filtered = state.filterCategory != null;
              return IconButton(
                tooltip: 'Filter by category',
                onPressed: () => showCategoryFilterSheet(context),
                icon: Icon(
                  filtered ? Icons.filter_alt : Icons.filter_alt_outlined,
                  size: 21,
                ),
                color: filtered ? AppColors.ink : AppColors.graphite,
              );
            },
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: BlocBuilder<TodoBloc, TodoState>(
            buildWhen: (p, c) => p.todos != c.todos,
            builder: (context, state) => TabBar(
              controller: _tabs,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              padding: const EdgeInsets.only(left: 16),
              tabs: [
                Tab(
                  height: 46,
                  child: _TabLabel(
                    label: 'Due',
                    count: dueBuckets(state.visible).values
                        .fold(0, (sum, list) => sum + list.length),
                  ),
                ),
                for (final status in _board)
                  Tab(
                    height: 46,
                    child: _TabLabel(
                      label: status.label,
                      count: state.countOf(status),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      body: BlocBuilder<TodoBloc, TodoState>(
        builder: (context, state) {
          switch (state.loadStatus) {
            case TodoLoadStatus.initial:
            case TodoLoadStatus.loading:
              return const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              );
            case TodoLoadStatus.failure:
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    state.errorMessage ?? 'Something went wrong.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.graphite),
                  ),
                ),
              );
            case TodoLoadStatus.success:
              return TabBarView(
                controller: _tabs,
                children: [
                  _DueView(buckets: dueBuckets(state.visible)),
                  for (final status in _board)
                    TodoList(todos: state.byStatus(status)),
                ],
              );
          }
        },
      ),
    );
  }
}

/// 'Tasks' plus a live count of everything still open.
class _TasksTitle extends StatelessWidget {
  const _TasksTitle();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        const Text('Tasks'),
        const SizedBox(width: 10),
        Flexible(
          child: BlocBuilder<TodoBloc, TodoState>(
            buildWhen: (p, c) =>
                p.openCount != c.openCount ||
                p.filterCategory != c.filterCategory,
            builder: (context, state) {
              final category = state.filterCategory;
              return Text(
                category == null
                    ? '${state.openCount} OPEN'
                    : '${category.name.toUpperCase()} · '
                        '${state.openCount} OPEN',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w500,
                  color: AppColors.ash,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _TabLabel extends StatelessWidget {
  const _TabLabel({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label),
        if (count > 0) ...[
          const SizedBox(width: 6),
          Text(
            '$count',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.ash,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ],
    );
  }
}

/// Everything worth acting on now, grouped and flattened into one list so the
/// answer to "what next" does not depend on which column you happen to open.
class _DueView extends StatelessWidget {
  const _DueView({required this.buckets});

  final Map<DueBucket, List<Todo>> buckets;

  @override
  Widget build(BuildContext context) {
    if (buckets.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Nothing due.',
            style: TextStyle(color: AppColors.ash, fontSize: 15),
          ),
        ),
      );
    }

    return SlidableAutoCloseBehavior(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 108),
        children: [
          for (final entry in buckets.entries) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 4),
              child: Text(
                '${entry.key.label.toUpperCase()}  ${entry.value.length}',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w600,
                  // Overdue is the only label allowed to pull focus.
                  color: entry.key == DueBucket.overdue
                      ? AppColors.ink
                      : AppColors.ash,
                ),
              ),
            ),
            for (final todo in entry.value) ...[
              TodoTile(todo: todo),
              const Padding(
                padding: EdgeInsets.only(left: 24),
                child: Divider(),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
