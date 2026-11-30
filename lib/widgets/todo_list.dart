import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../blocs/todo/todo_bloc.dart';
import '../models/task_dates.dart';
import '../models/task_status.dart';
import '../models/todo.dart';
import '../theme.dart';
import 'category_picker_sheet.dart';
import 'description_sheet.dart';
import 'repeat_picker_sheet.dart';
import 'rename_task_sheet.dart';
import 'split_task_sheet.dart';

IconData taskStatusIcon(TaskStatus status) => switch (status) {
  TaskStatus.backlog => Icons.circle_outlined,
  TaskStatus.todo => Icons.radio_button_unchecked,
  TaskStatus.inProgress => Icons.timelapse,
  TaskStatus.done => Icons.check_circle,
  TaskStatus.archived => Icons.inventory_2_outlined,
};

Color taskStatusTint(TaskStatus status) => switch (status) {
  TaskStatus.backlog || TaskStatus.archived => AppColors.ash,
  TaskStatus.todo || TaskStatus.inProgress => AppColors.ink,
  TaskStatus.done => AppColors.graphite,
};

class TodoList extends StatelessWidget {
  const TodoList({
    required this.todos,
    this.emptyLabel = 'Nothing here.',
    super.key,
  });

  final List<Todo> todos;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    if (todos.isEmpty) {
      return Center(
        child: Text(
          emptyLabel,
          style: const TextStyle(color: AppColors.ash, fontSize: 15),
        ),
      );
    }
    return SlidableAutoCloseBehavior(
      child: ListView.separated(
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: todos.length,
        separatorBuilder: (_, _) =>
            const Padding(padding: EdgeInsets.only(left: 24), child: Divider()),
        itemBuilder: (context, index) => TodoTile(todo: todos[index]),
      ),
    );
  }
}

class TodoTile extends StatelessWidget {
  const TodoTile({required this.todo, super.key});

  final Todo todo;

  Future<void> _openStatusSheet(BuildContext context) async {
    final bloc = context.read<TodoBloc>();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.paper,
      showDragHandle: true,
      // Scrollable and height-capped: this sheet has grown to nine rows and
      // overflows on a short screen otherwise.
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The title doubles as the rename affordance.
              InkWell(
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  showRenameTaskSheet(context, todo);
                },
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 20, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          todo.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(
                        Icons.edit_outlined,
                        size: 18,
                        color: AppColors.ash,
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(),
              // Archive is offered here even though it has no tab, so a task can
              // always be filed away or pulled back out.
              for (final status in TaskStatus.values)
                ListTile(
                  leading: Icon(
                    taskStatusIcon(status),
                    size: 20,
                    color: taskStatusTint(status),
                  ),
                  title: Text(status.label),
                  trailing: status == todo.status
                      ? const Icon(Icons.check, size: 18, color: AppColors.ink)
                      : null,
                  onTap: () {
                    bloc.add(TodoStatusChanged(todo, status));
                    Navigator.of(sheetContext).pop();
                  },
                ),
              const Divider(),
              ListTile(
                leading: const Icon(
                  Icons.sell_outlined,
                  size: 20,
                  color: AppColors.graphite,
                ),
                title: const Text('Category'),
                trailing: Text(
                  todo.categoryName ?? 'None',
                  style: const TextStyle(fontSize: 14, color: AppColors.ash),
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  showCategoryPickerSheet(context, todo);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.event_outlined,
                  size: 20,
                  color: AppColors.graphite,
                ),
                title: const Text('Deadline'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      todo.deadline == null
                          ? 'None'
                          : formatDeadline(todo.deadline!),
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.ash,
                      ),
                    ),
                    if (todo.deadline != null)
                      IconButton(
                        tooltip: 'Clear deadline',
                        onPressed: () {
                          bloc.add(TodoDeadlineChanged(todo, null));
                          Navigator.of(sheetContext).pop();
                        },
                        icon: const Icon(Icons.close, size: 16),
                        color: AppColors.ash,
                      ),
                  ],
                ),
                onTap: () async {
                  final now = DateTime.now();
                  final picked = await showDatePicker(
                    context: sheetContext,
                    initialDate: todo.deadline ?? now,
                    firstDate: DateTime(now.year - 1),
                    lastDate: DateTime(now.year + 5),
                  );
                  if (picked != null) {
                    bloc.add(TodoDeadlineChanged(todo, picked));
                  }
                  if (sheetContext.mounted) {
                    Navigator.of(sheetContext).pop();
                  }
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.repeat,
                  size: 20,
                  color: AppColors.graphite,
                ),
                title: const Text('Repeat'),
                subtitle: todo.deadline == null
                    ? const Text(
                        'Needs a deadline to step forward from',
                        style: TextStyle(fontSize: 12, color: AppColors.ash),
                      )
                    : null,
                trailing: Text(
                  todo.repeat.label,
                  style: const TextStyle(fontSize: 14, color: AppColors.ash),
                ),
                // Without a deadline there is nothing to advance.
                enabled: todo.deadline != null,
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  showRepeatPickerSheet(context, todo);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.notes,
                  size: 20,
                  color: AppColors.graphite,
                ),
                title: const Text('Description'),
                trailing: Text(
                  todo.hasDescription ? 'Edit' : 'None',
                  style: const TextStyle(fontSize: 14, color: AppColors.ash),
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  showDescriptionSheet(context, todo);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.call_split,
                  size: 20,
                  color: AppColors.graphite,
                ),
                title: const Text('Split into tasks'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  showSplitTaskSheet(context, todo);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.delete_outline,
                  size: 20,
                  color: AppColors.graphite,
                ),
                title: const Text(
                  'Delete',
                  style: TextStyle(color: AppColors.graphite),
                ),
                onTap: () {
                  bloc.add(TodoDeleted(todo.id));
                  Navigator.of(sheetContext).pop();
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final muted =
        todo.status == TaskStatus.done || todo.status == TaskStatus.archived;
    final next = todo.status.next;

    return Slidable(
      key: ValueKey(todo.id),
      // Swipe right acts on release — no button to tap. openThreshold sits
      // just under 1 so the pane can never come to rest open; a drag either
      // passes dismissThreshold and moves the task, or springs back.
      startActionPane: next == null
          ? null
          : ActionPane(
              motion: const BehindMotion(),
              // ActionPane only takes the dismiss path once the drag passes
              // extentRatio, so a narrow pane is what makes the swipe act.
              // openThreshold above extentRatio then removes the resting-open
              // state entirely: releasing either moves the task or snaps back.
              extentRatio: 0.25,
              openThreshold: 0.99,
              dismissible: DismissiblePane(
                dismissThreshold: 0.2,
                closeOnCancel: true,
                onDismissed: () =>
                    context.read<TodoBloc>().add(TodoStatusChanged(todo, next)),
              ),
              children: [
                // Shown only while the finger is down, as a label for what
                // releasing will do.
                SlidableAction(
                  onPressed: (_) => context.read<TodoBloc>().add(
                    TodoStatusChanged(todo, next),
                  ),
                  backgroundColor: AppColors.mist,
                  foregroundColor: AppColors.ink,
                  icon: taskStatusIcon(next),
                  label: next.label,
                ),
              ],
            ),
      // Swipe left only reveals the bin; the tap is what deletes, with no
      // confirmation step.
      endActionPane: ActionPane(
        motion: const BehindMotion(),
        extentRatio: 0.22,
        children: [
          SlidableAction(
            onPressed: (_) =>
                context.read<TodoBloc>().add(TodoDeleted(todo.id)),
            backgroundColor: AppColors.mist,
            foregroundColor: AppColors.graphite,
            icon: Icons.delete_outline,
          ),
        ],
      ),
      child: InkWell(
        onTap: () => _openStatusSheet(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 20, 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                taskStatusIcon(todo.status),
                size: 20,
                color: taskStatusTint(todo.status),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      todo.title,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.35,
                        color: muted ? AppColors.ash : AppColors.ink,
                        decoration: todo.isDone
                            ? TextDecoration.lineThrough
                            : null,
                        decorationColor: AppColors.ash,
                      ),
                    ),
                    if (todo.hasCategory ||
                        todo.deadline != null ||
                        todo.hasDescription) ...[
                      const SizedBox(height: 5),
                      _TodoMeta(todo: todo),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The one-line strip under a task title: category, deadline, and a mark that
/// there is more text behind the row.
class _TodoMeta extends StatelessWidget {
  const _TodoMeta({required this.todo});

  final Todo todo;

  @override
  Widget build(BuildContext context) {
    final deadline = todo.deadline;
    // An overdue date is the only thing on this strip allowed to pull focus,
    // and it does it with weight rather than colour.
    final overdue =
        deadline != null &&
        isOverdue(deadline) &&
        todo.status != TaskStatus.done &&
        todo.status != TaskStatus.archived;

    const base = TextStyle(
      fontSize: 10,
      letterSpacing: 1.2,
      fontWeight: FontWeight.w500,
      color: AppColors.ash,
    );

    return Row(
      children: [
        if (todo.hasCategory)
          Flexible(
            child: Text(
              todo.categoryName!.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: base,
            ),
          ),
        if (todo.hasCategory && deadline != null)
          const Text('  ·  ', style: base),
        if (deadline != null)
          Text(
            formatDeadline(deadline).toUpperCase(),
            style: overdue
                ? base.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w700,
                  )
                : base,
          ),
        if (todo.repeat.repeats) ...[
          const SizedBox(width: 8),
          const Icon(Icons.repeat, size: 12, color: AppColors.ash),
        ],
        if (todo.hasDescription) ...[
          const SizedBox(width: 8),
          const Icon(Icons.notes, size: 12, color: AppColors.ash),
        ],
      ],
    );
  }
}
