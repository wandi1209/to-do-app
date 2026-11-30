import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/todo/todo_bloc.dart';
import '../models/task_status.dart';
import '../widgets/todo_list.dart';

class ArchivePage extends StatelessWidget {
  const ArchivePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 8,
        title: const Text('Archive'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(),
        ),
      ),
      body: BlocBuilder<TodoBloc, TodoState>(
        buildWhen: (p, c) => p.todos != c.todos,
        builder: (context, state) => TodoList(
          todos: state.allByStatus(TaskStatus.archived),
          emptyLabel: 'Nothing archived.',
        ),
      ),
    );
  }
}
