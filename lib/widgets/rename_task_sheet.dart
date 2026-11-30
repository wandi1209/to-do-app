import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/todo/todo_bloc.dart';
import '../models/todo.dart';
import '../theme.dart';

Future<void> showRenameTaskSheet(BuildContext context, Todo todo) {
  final bloc = context.read<TodoBloc>();

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.paper,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
      ),
      child: _RenameTaskSheet(bloc: bloc, todo: todo),
    ),
  );
}

class _RenameTaskSheet extends StatefulWidget {
  const _RenameTaskSheet({required this.bloc, required this.todo});

  final TodoBloc bloc;
  final Todo todo;

  @override
  State<_RenameTaskSheet> createState() => _RenameTaskSheetState();
}

class _RenameTaskSheetState extends State<_RenameTaskSheet> {
  late final _controller = TextEditingController(text: widget.todo.title)
    // Caret at the end rather than a fully selected field: renames are
    // usually a fix to the tail, not a rewrite.
    ..selection = TextSelection.collapsed(offset: widget.todo.title.length);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    if (_controller.text.trim().isEmpty) return;
    widget.bloc.add(TodoTitleChanged(widget.todo, _controller.text));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Rename task',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              autofocus: true,
              maxLines: null,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              cursorColor: AppColors.ink,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(onPressed: _save, child: const Text('Save')),
            ),
          ],
        ),
      ),
    );
  }
}
