import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/todo/todo_bloc.dart';
import '../models/todo.dart';
import '../theme.dart';

Future<void> showDescriptionSheet(BuildContext context, Todo todo) {
  final bloc = context.read<TodoBloc>();

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.paper,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
      ),
      child: _DescriptionSheet(bloc: bloc, todo: todo),
    ),
  );
}

class _DescriptionSheet extends StatefulWidget {
  const _DescriptionSheet({required this.bloc, required this.todo});

  final TodoBloc bloc;
  final Todo todo;

  @override
  State<_DescriptionSheet> createState() => _DescriptionSheetState();
}

class _DescriptionSheetState extends State<_DescriptionSheet> {
  late final _controller =
      TextEditingController(text: widget.todo.description ?? '');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    widget.bloc.add(TodoDescriptionChanged(widget.todo, _controller.text));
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
              'Description',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              widget.todo.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, color: AppColors.ash),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              autofocus: true,
              maxLines: null,
              minLines: 3,
              cursorColor: AppColors.ink,
              style: const TextStyle(fontSize: 15, height: 1.45),
              decoration: const InputDecoration(
                hintText: 'Notes, links, anything',
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              // An emptied field saves as no description at all.
              child: FilledButton(onPressed: _save, child: const Text('Save')),
            ),
          ],
        ),
      ),
    );
  }
}
