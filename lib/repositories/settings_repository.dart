import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/reminder_settings.dart';

class SettingsRepository {
  SettingsRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _user(String uid) =>
      _firestore.collection('users').doc(uid);

  Stream<ReminderSettings> watchReminderSettings(String uid) =>
      _user(uid).snapshots().map(
            (snap) => ReminderSettings.fromMap(
              snap.data()?['reminders'] as Map<String, dynamic>?,
            ),
          );

  /// Merges, so writing settings never clobbers anything else on the user doc.
  Future<void> saveReminderSettings(String uid, ReminderSettings settings) =>
      _user(uid).set(
        {'reminders': settings.toMap()},
        SetOptions(merge: true),
      );
}
