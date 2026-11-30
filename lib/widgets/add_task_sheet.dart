import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/category/category_bloc.dart';
import '../blocs/todo/todo_bloc.dart';
import '../models/category.dart';
import '../models/recurrence.dart';
import '../models/task_dates.dart';
import '../models/task_status.dart';
import '../theme.dart';

/// New tasks start in Backlog; the chips are there to override that, not to
/// make the caller decide.
Future<void> showAddTaskSheet(
  BuildContext context, {
  TaskStatus initialStatus = TaskStatus.defaultStatus,
  Category? initialCategory,
}) {
  // Captured here: the sheet builds under the root navigator, outside the
  // provider subtree that owns these blocs.
  final todoBloc = context.read<TodoBloc>();
  final categoryBloc = context.read<CategoryBloc>();

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.paper,
    builder: (sheetContext) => BlocProvider<CategoryBloc>.value(
      value: categoryBloc,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
        ),
        child: _AddTaskSheet(
          bloc: todoBloc,
          initialStatus: initialStatus,
          initialCategory: initialCategory,
        ),
      ),
    ),
  );
}

class _AddTaskSheet extends StatefulWidget {
  const _AddTaskSheet({
    required this.bloc,
    required this.initialStatus,
    this.initialCategory,
  });

  final TodoBloc bloc;
  final TaskStatus initialStatus;
  final Category? initialCategory;

  @override
  State<_AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<_AddTaskSheet> {
  final _controller = TextEditingController();
  late TaskStatus _status = widget.initialStatus;
  late Category? _category = widget.initialCategory;
  bool _categoryTouched = false;
  DateTime? _deadline;
  Recurrence _repeat = Recurrence.none;
  bool _showDescription = false;
  final _descriptionController = TextEditingController();
  final _descriptionFocus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _descriptionController.dispose();
    _descriptionFocus.dispose();
    super.dispose();
  }

  /// autofocus would be ignored here: the title field already holds focus in
  /// this scope, and Flutter only honours autofocus when nothing else does.
  /// Without this the typing lands in the title.
  void _revealDescription() {
    setState(() => _showDescription = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _descriptionFocus.requestFocus();
    });
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => _deadline = picked);
  }

  void _submit() {
    if (_controller.text.trim().isEmpty) return;
    final description = _descriptionController.text.trim();
    widget.bloc.add(
      TodoAdded(
        _controller.text,
        status: _status,
        category: _category,
        description: description.isEmpty ? null : description,
        deadline: _deadline,
        repeat: _deadline == null ? Recurrence.none : _repeat,
      ),
    );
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
              'New task',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              cursorColor: AppColors.ink,
              style: const TextStyle(fontSize: 16),
              decoration: const InputDecoration(
                hintText: 'What needs doing?',
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'STATUS',
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w500,
                color: AppColors.ash,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final status in TaskStatus.board)
                  _StatusChip(
                    label: status.label,
                    selected: status == _status,
                    onTap: () => setState(() => _status = status),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            BlocBuilder<CategoryBloc, CategoryState>(
              buildWhen: (p, c) => p.categories != c.categories,
              builder: (context, state) {
                // The sheet can open before the first categories snapshot
                // lands; adopt the default as soon as it does.
                if (!_categoryTouched &&
                    _category == null &&
                    state.defaultCategory != null) {
                  _category = state.defaultCategory;
                }
                final selected = _category;
                // The filter may point at a category deleted since; keep it
                // visible so the chip row matches what will actually be saved.
                final orphaned = selected != null &&
                    !state.categories.any((c) => c.id == selected.id);
                if (state.categories.isEmpty && !orphaned) {
                  return const SizedBox.shrink();
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'CATEGORY',
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 1.4,
                        fontWeight: FontWeight.w500,
                        color: AppColors.ash,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final category in state.categories)
                          _StatusChip(
                            label: category.name,
                            selected: selected?.id == category.id,
                            onTap: () => setState(() {
                              _category = category;
                              _categoryTouched = true;
                            }),
                          ),
                        if (orphaned)
                          _StatusChip(
                            label: selected.name,
                            selected: true,
                            onTap: () {},
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
            // Deadline and description stay out of the way until asked for:
            // most tasks are a single line.
            Wrap(
              spacing: 8,
              children: [
                if (_deadline == null)
                  _AddFieldButton(
                    icon: Icons.event_outlined,
                    label: 'Add deadline',
                    onTap: _pickDeadline,
                  ),
                if (!_showDescription)
                  _AddFieldButton(
                    icon: Icons.notes,
                    label: 'Add description',
                    onTap: _revealDescription,
                  ),
              ],
            ),
            if (_deadline != null) ...[
              const SizedBox(height: 12),
              _FieldRow(
                icon: Icons.event_outlined,
                onTap: _pickDeadline,
                onRemove: () => setState(() {
                  _deadline = null;
                  // A repeat with no deadline has nothing to step forward.
                  _repeat = Recurrence.none;
                }),
                child: Text(
                  formatDeadline(_deadline!),
                  style: const TextStyle(fontSize: 15),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'REPEAT',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w500,
                  color: AppColors.ash,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final recurrence in Recurrence.values)
                    _StatusChip(
                      label: recurrence == Recurrence.none
                          ? 'Once'
                          : recurrence.label,
                      selected: _repeat == recurrence,
                      onTap: () => setState(() => _repeat = recurrence),
                    ),
                ],
              ),
            ],
            if (_showDescription) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _descriptionController,
                focusNode: _descriptionFocus,
                maxLines: null,
                minLines: 2,
                cursorColor: AppColors.ink,
                style: const TextStyle(fontSize: 15, height: 1.45),
                decoration: InputDecoration(
                  hintText: 'Notes, links, anything',
                  suffixIcon: IconButton(
                    tooltip: 'Remove description',
                    onPressed: () => setState(() {
                      _showDescription = false;
                      _descriptionController.clear();
                    }),
                    icon: const Icon(Icons.close, size: 18),
                    color: AppColors.ash,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submit,
                child: const Text('Add task'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The dashed-looking "Add X" affordance.
class _AddFieldButton extends StatelessWidget {
  const _AddFieldButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 17),
      label: Text(label),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.graphite,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        textStyle: const TextStyle(fontSize: 14),
        shape: const StadiumBorder(
          side: BorderSide(color: AppColors.mist),
        ),
      ),
    );
  }
}

/// A revealed optional field, with the affordance to drop it again.
class _FieldRow extends StatelessWidget {
  const _FieldRow({
    required this.icon,
    required this.child,
    required this.onRemove,
    this.onTap,
  });

  final IconData icon;
  final Widget child;
  final VoidCallback onRemove;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.fog,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          Icon(icon, size: 17, color: AppColors.graphite),
          const SizedBox(width: 12),
          Expanded(
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 15),
                child: child,
              ),
            ),
          ),
          IconButton(
            onPressed: onRemove,
            icon: const Icon(Icons.close, size: 18),
            color: AppColors.ash,
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.ink : AppColors.paper,
          border: Border.all(
            color: selected ? AppColors.ink : AppColors.mist,
          ),
          borderRadius: BorderRadius.circular(100),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
            color: selected ? AppColors.paper : AppColors.graphite,
          ),
        ),
      ),
    );
  }
}
