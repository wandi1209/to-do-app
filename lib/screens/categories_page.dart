import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../blocs/category/category_bloc.dart';
import '../blocs/todo/todo_bloc.dart';
import '../models/category.dart';
import '../models/task_status.dart';
import '../theme.dart';
import '../widgets/rename_category_sheet.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({required this.onOpenFiltered, super.key});

  /// Called after a category is picked, so the shell can switch to the board.
  final VoidCallback onOpenFiltered;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 24,
        title: const Text('Categories'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(),
        ),
      ),
      body: BlocBuilder<CategoryBloc, CategoryState>(
        builder: (context, state) {
          switch (state.loadStatus) {
            case CategoryLoadStatus.initial:
            case CategoryLoadStatus.loading:
              return const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              );
            case CategoryLoadStatus.failure:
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
            case CategoryLoadStatus.success:
              return SlidableAutoCloseBehavior(
                // One scrolling column: the add control and the note follow
                // the list instead of being stranded at the bottom of the
                // screen with a void in between.
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 108),
                  children: [
                    if (state.categories.isEmpty)
                      const _EmptyHint()
                    else ...[
                      _SectionLabel(count: state.categories.length),
                      for (final category in state.categories) ...[
                        _CategoryTile(
                          category: category,
                          onOpenFiltered: onOpenFiltered,
                        ),
                        const Padding(
                          padding: EdgeInsets.only(left: 24),
                          child: Divider(),
                        ),
                      ],
                    ],
                    const _AddCategory(),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(24, 20, 24, 0),
                      child: Text(
                        'Deleting a category leaves existing tasks untouched '
                        '— they keep the name they were filed under.',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.5,
                          color: AppColors.ash,
                        ),
                      ),
                    ),
                  ],
                ),
              );
          }
        },
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
      child: Text(
        '$count ${count == 1 ? "CATEGORY" : "CATEGORIES"}',
        style: const TextStyle(
          fontSize: 11,
          letterSpacing: 1.4,
          fontWeight: FontWeight.w500,
          color: AppColors.ash,
        ),
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(24, 48, 24, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'No categories yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.3,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Group tasks by where they belong — a class, a client, '
            'a one-off event.',
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
              color: AppColors.graphite,
            ),
          ),
          SizedBox(height: 12),
        ],
      ),
    );
  }
}

/// Hidden behind a labelled button until asked for, the same way the optional
/// task fields work. Keeps a bare text field off the top of the screen.
class _AddCategory extends StatefulWidget {
  const _AddCategory();

  @override
  State<_AddCategory> createState() => _AddCategoryState();
}

class _AddCategoryState extends State<_AddCategory> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _open = false;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _reveal() {
    setState(() => _open = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  void _submit() {
    if (_controller.text.trim().isEmpty) return;
    context.read<CategoryBloc>().add(CategoryAdded(_controller.text));
    _controller.clear();
    // Categories tend to be added in a burst, so keep the caret here.
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    if (!_open) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
        child: Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _reveal,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add category'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.graphite,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              textStyle: const TextStyle(fontSize: 14),
              shape: const StadiumBorder(
                side: BorderSide(color: AppColors.mist),
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          TextField(
            controller: _controller,
            focusNode: _focusNode,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            onChanged: (_) => setState(() {}),
            cursorColor: AppColors.ink,
            style: const TextStyle(fontSize: 16),
            decoration: const InputDecoration(hintText: 'Category name'),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => setState(() {
                  _open = false;
                  _controller.clear();
                }),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.graphite,
                  textStyle: const TextStyle(fontSize: 14),
                ),
                child: const Text('Cancel'),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _controller.text.trim().isEmpty ? null : _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.ink,
                  foregroundColor: AppColors.paper,
                  disabledBackgroundColor: AppColors.mist,
                  disabledForegroundColor: AppColors.ash,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 12,
                  ),
                  shape: const StadiumBorder(),
                  textStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                child: const Text('Add'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.onOpenFiltered});

  final Category category;
  final VoidCallback onOpenFiltered;

  void _openFiltered(BuildContext context) {
    context.read<TodoBloc>().add(TodoFilterChanged(category));
    onOpenFiltered();
  }

  @override
  Widget build(BuildContext context) {
    return Slidable(
      key: ValueKey(category.id),
      // Tapping the row filters the board, so editing lives behind a swipe.
      // The default category offers rename only — it cannot be deleted.
      endActionPane: ActionPane(
        motion: const BehindMotion(),
        extentRatio: category.isDefault ? 0.22 : 0.44,
        children: [
          SlidableAction(
            onPressed: (_) => showRenameCategorySheet(context, category),
            backgroundColor: AppColors.mist,
            foregroundColor: AppColors.graphite,
            icon: Icons.edit_outlined,
          ),
          if (!category.isDefault)
            SlidableAction(
              onPressed: (_) =>
                  context.read<CategoryBloc>().add(CategoryDeleted(category)),
              backgroundColor: AppColors.mist,
              foregroundColor: AppColors.graphite,
              icon: Icons.delete_outline,
            ),
        ],
      ),
      child: InkWell(
        onTap: () => _openFiltered(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 20, 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.sell_outlined,
                  size: 18,
                  color: AppColors.graphite,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            category.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                        if (category.isDefault) ...[
                          const SizedBox(width: 8),
                          const Text(
                            'DEFAULT',
                            style: TextStyle(
                              fontSize: 9,
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ash,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 5),
                    _CategoryLoad(categoryId: category.id),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, size: 20, color: AppColors.ash),
            ],
          ),
        ),
      ),
    );
  }
}

/// What is actually in flight for a category: To Do and On Progress only.
/// Backlog is not work yet, and Done and Archive are not work any more.
class _CategoryLoad extends StatelessWidget {
  const _CategoryLoad({required this.categoryId});

  final String categoryId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodoBloc, TodoState>(
      buildWhen: (p, c) => p.todos != c.todos,
      builder: (context, state) {
        final backlog = state.countInCategory(categoryId, TaskStatus.backlog);
        final todo = state.countInCategory(categoryId, TaskStatus.todo);
        final progress = state.countInCategory(
          categoryId,
          TaskStatus.inProgress,
        );

        const style = TextStyle(
          fontSize: 10,
          letterSpacing: 1.2,
          fontWeight: FontWeight.w500,
          color: AppColors.ash,
        );

        // Backlog counts here. Leaving it out made a category holding four
        // backlog tasks report "nothing active", which reads as empty.
        if (backlog == 0 && todo == 0 && progress == 0) {
          return const Text('NO OPEN TASKS', style: style);
        }

        return Text(
          [
            if (backlog > 0) '$backlog BACKLOG',
            if (todo > 0) '$todo TO DO',
            if (progress > 0) '$progress ON PROGRESS',
          ].join('  ·  '),
          style: style,
        );
      },
    );
  }
}
