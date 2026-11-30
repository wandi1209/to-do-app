import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/category/category_bloc.dart';
import '../blocs/todo/todo_bloc.dart';
import '../theme.dart';

Future<void> showCategoryFilterSheet(BuildContext context) {
  final todoBloc = context.read<TodoBloc>();
  final categoryBloc = context.read<CategoryBloc>();

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.paper,
    showDragHandle: true,
    builder: (sheetContext) => MultiBlocProvider(
      providers: [
        BlocProvider<TodoBloc>.value(value: todoBloc),
        BlocProvider<CategoryBloc>.value(value: categoryBloc),
      ],
      child: SafeArea(
        child: BlocBuilder<CategoryBloc, CategoryState>(
          builder: (context, categoryState) =>
              BlocBuilder<TodoBloc, TodoState>(
            buildWhen: (p, c) => p.filterCategory != c.filterCategory,
            builder: (context, todoState) {
              final active = todoState.filterCategory;
              // A category deleted while it was the active filter is no
              // longer in the list, but the filter still works — so it keeps
              // its own row until you switch away.
              final orphaned = active != null &&
                  categoryState.byId(active.id) == null;

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(24, 0, 24, 12),
                    child: Text(
                      'Filter by category',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    title: const Text('All categories'),
                    trailing: active == null
                        ? const Icon(
                            Icons.check,
                            size: 18,
                            color: AppColors.ink,
                          )
                        : null,
                    onTap: () {
                      todoBloc.add(const TodoFilterChanged(null));
                      Navigator.of(sheetContext).pop();
                    },
                  ),
                  for (final category in categoryState.categories)
                    ListTile(
                      title: Text(category.name),
                      trailing: category.id == active?.id
                          ? const Icon(
                              Icons.check,
                              size: 18,
                              color: AppColors.ink,
                            )
                          : null,
                      onTap: () {
                        todoBloc.add(TodoFilterChanged(category));
                        Navigator.of(sheetContext).pop();
                      },
                    ),
                  if (orphaned)
                    ListTile(
                      title: Text(
                        active.name,
                        style: const TextStyle(color: AppColors.ash),
                      ),
                      subtitle: const Text(
                        'Category deleted',
                        style: TextStyle(fontSize: 12, color: AppColors.ash),
                      ),
                      trailing: const Icon(
                        Icons.check,
                        size: 18,
                        color: AppColors.ash,
                      ),
                    ),
                  if (categoryState.categories.isEmpty && !orphaned)
                    const Padding(
                      padding: EdgeInsets.fromLTRB(24, 16, 24, 8),
                      child: Text(
                        'No categories yet. Add one from Profile.',
                        style: TextStyle(fontSize: 13, color: AppColors.ash),
                      ),
                    ),
                  const SizedBox(height: 8),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}
