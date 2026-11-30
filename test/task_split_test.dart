import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/models/task_split.dart';

void main() {
  group('parseSplitTitles', () {
    test('trims each line', () {
      expect(parseSplitTitles(['  audit  ', 'sketch']), ['audit', 'sketch']);
    });

    test('drops blank and whitespace-only rows', () {
      expect(parseSplitTitles(['audit', '', '   ', 'sketch']),
          ['audit', 'sketch']);
    });

    test('keeps the typed order', () {
      expect(parseSplitTitles(['c', 'a', 'b']), ['c', 'a', 'b']);
    });

    test('is empty when nothing was typed', () {
      expect(parseSplitTitles(['', '  ']), isEmpty);
    });
  });
}
