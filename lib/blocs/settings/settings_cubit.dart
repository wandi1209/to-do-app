import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/reminder_settings.dart';
import '../../repositories/settings_repository.dart';

/// A Cubit rather than a Bloc: two numbers and a switch do not need an event
/// vocabulary.
class SettingsCubit extends Cubit<ReminderSettings> {
  SettingsCubit({required this._settingsRepository, required this._uid})
      : super(ReminderSettings.defaults) {
    _subscription = _settingsRepository
        .watchReminderSettings(_uid)
        .listen(emit, onError: (Object _) {});
  }

  final SettingsRepository _settingsRepository;
  final String _uid;
  late final StreamSubscription<ReminderSettings> _subscription;

  Future<void> setEnabled(bool enabled) =>
      _save(state.copyWith(enabled: enabled));

  Future<void> setDaysBefore(int days) =>
      _save(state.copyWith(daysBefore: days));

  Future<void> setHour(int hour) => _save(state.copyWith(hour: hour));

  Future<void> _save(ReminderSettings settings) async {
    // Emitted straight away so the sheet reacts without waiting for the
    // round trip; the snapshot will confirm it a moment later.
    emit(settings);
    try {
      await _settingsRepository.saveReminderSettings(_uid, settings);
    } on Object {
      // A failed write leaves the stream to correct the optimistic value.
    }
  }

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
