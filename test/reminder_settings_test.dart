import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/models/reminder_settings.dart';

void main() {
  group('ReminderSettings.fromMap', () {
    test('falls back to the defaults when nothing is stored', () {
      expect(ReminderSettings.fromMap(null), ReminderSettings.defaults);
      expect(ReminderSettings.fromMap(const {}), ReminderSettings.defaults);
    });

    test('reads stored values', () {
      final settings = ReminderSettings.fromMap(const {
        'enabled': false,
        'daysBefore': 3,
        'hour': 19,
      });

      expect(settings.enabled, isFalse);
      expect(settings.daysBefore, 3);
      expect(settings.hour, 19);
    });

    test('rejects out-of-range and wrongly typed values', () {
      final settings = ReminderSettings.fromMap(const {
        'daysBefore': 99,
        'hour': -4,
      });

      expect(settings.daysBefore, ReminderSettings.defaults.daysBefore);
      expect(settings.hour, ReminderSettings.defaults.hour);

      final wrongTypes = ReminderSettings.fromMap(const {
        'daysBefore': '2',
        'hour': 8.5,
      });

      expect(wrongTypes.daysBefore, ReminderSettings.defaults.daysBefore);
      expect(wrongTypes.hour, ReminderSettings.defaults.hour);
    });

    test('survives a round trip through toMap', () {
      const original = ReminderSettings(
        enabled: false,
        daysBefore: 2,
        hour: 21,
      );

      expect(ReminderSettings.fromMap(original.toMap()), original);
    });
  });

  group('labels', () {
    test('describe the lead time in words', () {
      expect(const ReminderSettings(daysBefore: 0).daysLabel, 'On the day');
      expect(const ReminderSettings(daysBefore: 1).daysLabel, '1 day before');
      expect(const ReminderSettings(daysBefore: 3).daysLabel, '3 days before');
    });

    test('pad the hour', () {
      expect(const ReminderSettings(hour: 8).hourLabel, '08:00');
      expect(const ReminderSettings(hour: 19).hourLabel, '19:00');
    });
  });
}
