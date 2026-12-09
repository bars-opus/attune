import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/reminder_model.dart';

class RemindersRepository {
  final SupabaseClient _supabase;

  RemindersRepository(this._supabase);

  Future<List<ReminderModel>> listReminders(String relationshipId) async {
    final response = await _supabase
        .from('reminders')
        .select()
        .eq('relationship_id', relationshipId)
        .order('remind_at');
    return (response as List)
        .map((row) => ReminderModel.fromJson(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  Future<ReminderModel> createReminder({
    required String relationshipId,
    required String createdBy,
    required String reminderType,
    required String title,
    String? note,
    required DateTime remindAt,
    required String recurrence,
    List<int> remindDaysBefore = const [0, 3],
  }) async {
    final response =
        await _supabase
            .from('reminders')
            .insert({
              'relationship_id': relationshipId,
              'created_by': createdBy,
              'reminder_type': reminderType,
              'title': title,
              'note': note,
              'remind_at': reminderDateString(remindAt),
              'recurrence': recurrence,
              'remind_days_before': remindDaysBefore,
            })
            .select()
            .single();
    return ReminderModel.fromJson(response);
  }

  Future<ReminderModel> updateReminder({
    required String id,
    String? reminderType,
    String? title,
    String? note,
    bool clearNote = false,
    DateTime? remindAt,
    String? recurrence,
    List<int>? remindDaysBefore,
  }) async {
    final updates = <String, dynamic>{};
    if (reminderType != null) updates['reminder_type'] = reminderType;
    if (title != null) updates['title'] = title;
    if (note != null || clearNote) updates['note'] = note;
    if (remindAt != null) updates['remind_at'] = reminderDateString(remindAt);
    if (recurrence != null) updates['recurrence'] = recurrence;
    if (remindDaysBefore != null) {
      updates['remind_days_before'] = remindDaysBefore;
    }

    final response =
        await _supabase
            .from('reminders')
            .update(updates)
            .eq('id', id)
            .select()
            .single();
    return ReminderModel.fromJson(response);
  }

  Future<void> deleteReminder(String id) async {
    await _supabase.from('reminders').delete().eq('id', id);
  }

  Future<void> linkReminderToTimelineEvent({
    required String reminderId,
    required String timelineEventId,
  }) async {
    await _supabase
        .from('reminders')
        .update({'linked_timeline_event_id': timelineEventId})
        .eq('id', reminderId);
  }
}
