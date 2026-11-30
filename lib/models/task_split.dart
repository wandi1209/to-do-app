/// Trims the raw text fields of the split sheet and drops the blank ones, so
/// an empty row left behind never becomes a task.
List<String> parseSplitTitles(Iterable<String> raw) =>
    raw.map((line) => line.trim()).where((line) => line.isNotEmpty).toList();
