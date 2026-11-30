import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/todo/todo_bloc.dart';
import '../models/task_split.dart';
import '../models/task_status.dart';
import '../models/todo.dart';
import '../theme.dart';

Future<void> showSplitTaskSheet(BuildContext context, Todo source) {
  // Captured here: the sheet builds under the root navigator, outside the
  // provider subtree that owns TodoBloc.
  final bloc = context.read<TodoBloc>();

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.paper,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
      ),
      child: _SplitTaskSheet(bloc: bloc, source: source),
    ),
  );
}

class _SplitTaskSheet extends StatefulWidget {
  const _SplitTaskSheet({required this.bloc, required this.source});

  final TodoBloc bloc;
  final Todo source;

  @override
  State<_SplitTaskSheet> createState() => _SplitTaskSheetState();
}

class _SplitTaskSheetState extends State<_SplitTaskSheet> {
  final _controllers = <TextEditingController>[
    TextEditingController(),
    TextEditingController(),
  ];

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  int get _pieceCount =>
      parseSplitTitles(_controllers.map((c) => c.text)).length;

  void _addRow() => setState(() => _controllers.add(TextEditingController()));

  void _removeRow(int index) {
    setState(() => _controllers.removeAt(index).dispose());
  }

  void _submit() {
    final titles = parseSplitTitles(_controllers.map((c) => c.text));
    if (titles.isEmpty) return;
    widget.bloc.add(TodoSplit(widget.source, titles));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final count = _pieceCount;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Split into tasks',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: widget.source.title),
                  const TextSpan(
                    text: '  will be replaced',
                    style: TextStyle(color: AppColors.ash),
                  ),
                ],
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.graphite,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    for (var i = 0; i < _controllers.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: TextField(
                          controller: _controllers[i],
                          autofocus: i == 0,
                          textInputAction: TextInputAction.next,
                          onChanged: (_) => setState(() {}),
                          cursorColor: AppColors.ink,
                          style: const TextStyle(fontSize: 15),
                          decoration: InputDecoration(
                            hintText: 'Step ${i + 1}',
                            suffixIcon: IconButton(
                              // Never leave fewer than one row on screen.
                              onPressed: _controllers.length > 1
                                  ? () => _removeRow(i)
                                  : null,
                              icon: const Icon(Icons.close, size: 18),
                              color: AppColors.ash,
                              disabledColor: AppColors.mist,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _addRow,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add step'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.graphite,
                padding: EdgeInsets.zero,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: count == 0 ? null : _submit,
                child: Text(
                  count == 0
                      ? 'Create tasks'
                      : 'Create $count ${count == 1 ? "task" : "tasks"} '
                          'in ${TaskStatus.todo.label}',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
