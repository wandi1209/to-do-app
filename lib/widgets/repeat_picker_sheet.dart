import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/todo/todo_bloc.dart';
import '../models/recurrence.dart';
import '../models/todo.dart';
import '../theme.dart';

Future<void> showRepeatPickerSheet(BuildContext context, Todo todo) {
  final bloc = context.read<TodoBloc>();

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.paper,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 0, 24, 12),
            child: Text(
              'Repeat',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          const Divider(),
          for (final recurrence in Recurrence.values)
            ListTile(
              title: Text(recurrence.label),
              trailing: recurrence == todo.repeat
                  ? const Icon(Icons.check, size: 18, color: AppColors.ink)
                  : null,
              onTap: () {
                bloc.add(TodoRepeatChanged(todo, recurrence));
                Navigator.of(sheetContext).pop();
              },
            ),
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 12, 24, 8),
            child: Text(
              'A repeating task opens its next copy when you mark it done, '
              'with the deadline stepped forward.',
              style: TextStyle(
                fontSize: 12,
                height: 1.5,
                color: AppColors.ash,
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}
