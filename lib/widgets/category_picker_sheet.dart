import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/category/category_bloc.dart';
import '../blocs/todo/todo_bloc.dart';
import '../models/todo.dart';
import '../theme.dart';

Future<void> showCategoryPickerSheet(BuildContext context, Todo todo) {
  final todoBloc = context.read<TodoBloc>();
  final categoryBloc = context.read<CategoryBloc>();

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.paper,
    showDragHandle: true,
    builder: (sheetContext) => BlocProvider<CategoryBloc>.value(
      value: categoryBloc,
      child: SafeArea(
        child: BlocBuilder<CategoryBloc, CategoryState>(
          builder: (context, state) {
            // A category deleted after this task was filed is not in the list
            // any more, so it gets its own row and stays selectable-looking.
            final orphaned = todo.hasCategory &&
                state.byId(todo.categoryId) == null;

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(24, 0, 24, 12),
                  child: Text(
                    'Category',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Divider(),
                for (final category in state.categories)
                  ListTile(
                    title: Text(category.name),
                    trailing: category.id == todo.categoryId
                        ? const Icon(
                            Icons.check,
                            size: 18,
                            color: AppColors.ink,
                          )
                        : null,
                    onTap: () {
                      todoBloc.add(TodoCategoryChanged(todo, category));
                      Navigator.of(sheetContext).pop();
                    },
                  ),
                if (orphaned)
                  ListTile(
                    title: Text(
                      todo.categoryName!,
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
                if (state.categories.isEmpty && !orphaned)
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
  );
}
