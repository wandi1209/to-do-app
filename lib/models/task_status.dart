/// The lifecycle a task moves through. [id] is what lands in Firestore, so it
/// must stay stable; [label] is what the UI shows.
enum TaskStatus {
  backlog('backlog', 'Backlog'),
  todo('todo', 'To Do'),
  inProgress('in_progress', 'On Progress'),
  done('done', 'Done'),
  archived('archived', 'Archive');

  const TaskStatus(this.id, this.label);

  final String id;
  final String label;

  static const defaultStatus = TaskStatus.backlog;

  static TaskStatus fromId(String? id) {
    for (final status in values) {
      if (status.id == id) return status;
    }
    return defaultStatus;
  }

  /// The statuses that get a tab on the board. Archive is deliberately left
  /// out — it is reachable from Profile, not from the day-to-day flow.
  static List<TaskStatus> get board =>
      values.where((s) => s != TaskStatus.archived).toList();

  /// The next step forward on the board, or null when there is nowhere left
  /// to go — Done is the end of the line, and Archive is off the board.
  TaskStatus? get next {
    final index = board.indexOf(this);
    if (index == -1 || index == board.length - 1) return null;
    return board[index + 1];
  }

  /// Valid ids, mirrored by the `status` check in firestore.rules.
  static List<String> get ids => values.map((s) => s.id).toList();
}
