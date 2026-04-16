import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/schedule_model.dart';
import '../../auth/data/auth_repository.dart';

final scheduleProvider =
    StateNotifierProvider<ScheduleNotifier, List<ScheduleModel>>((ref) {
      final user = ref.watch(authStateProvider).valueOrNull;
      final notifier = ScheduleNotifier(user?.uid);
      ref.onDispose(() => notifier.dispose());
      return notifier;
    });

// A provider to filter schedules by feederId
final scheduleForFeederProvider = Provider.family<List<ScheduleModel>, String>((
  ref,
  feederId,
) {
  final schedules = ref.watch(scheduleProvider);
  return schedules.where((s) => s.feederId == feederId).toList();
});

class ScheduleNotifier extends StateNotifier<List<ScheduleModel>> {
  final String? _userId;
  final _db = FirebaseFirestore.instance;
  final List<StreamSubscription> _subscriptions = [];

  ScheduleNotifier(this._userId) : super([]) {
    _initRealtimeListeners();
  }

  void _initRealtimeListeners() {
    for (var sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();

    if (_userId == null) {
      state = [];
      return;
    }

    final subscription = _db
        .collection('schedules')
        .where('ownerId', isEqualTo: _userId)
        .snapshots()
        .listen((snapshot) {
          final List<ScheduleModel> schedules = snapshot.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return ScheduleModel.fromJson(data);
          }).toList();
          state = schedules;
          _sort();
        });
    _subscriptions.add(subscription);
  }

  @override
  void dispose() {
    for (var sub in _subscriptions) {
      sub.cancel();
    }
    super.dispose();
  }

  Future<void> addSchedule(
    String feederId,
    String deviceId,
    String name,
    int hour,
    int minute,
    int amountGrams,
  ) async {
    try {
      await _db.collection('schedules').add({
        'feederId': feederId,
        'deviceId': deviceId,
        'ownerId': _userId,
        'name': name,
        'hour': hour,
        'minute': minute,
        'amountGrams': amountGrams,
        'isEnabled': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error adding schedule to Firestore: $e');
      rethrow;
    }
  }

  Future<void> removeSchedule(String id) async {
    try {
      await _db.collection('schedules').doc(id).delete();
    } catch (e) {
      print('Error removing schedule from Firestore: $e');
    }
  }

  Future<void> removeSchedules(List<String> ids) async {
    final batch = _db.batch();
    for (final id in ids) {
      batch.delete(_db.collection('schedules').doc(id));
    }
    await batch.commit();
  }

  Future<void> updateSchedule(
    String id,
    String name,
    int hour,
    int minute,
    int amountGrams,
  ) async {
    try {
      await _db.collection('schedules').doc(id).update({
        'name': name,
        'hour': hour,
        'minute': minute,
        'amountGrams': amountGrams,
      });
    } catch (e) {
      print('Error updating schedule in Firestore: $e');
      rethrow;
    }
  }

  Future<void> toggleSchedule(String id) async {
    final scheduleIndex = state.indexWhere((s) => s.id == id);
    if (scheduleIndex == -1) return;
    final schedule = state[scheduleIndex];
    final newEnabledStatus = !schedule.isEnabled;

    try {
      await _db.collection('schedules').doc(id).update({
        'isEnabled': newEnabledStatus,
      });
    } catch (e) {
      print('Error toggling schedule in Firestore: $e');
      rethrow;
    }
  }

  void _sort() {
    state = [...state]
      ..sort((a, b) {
        if (a.hour != b.hour) return a.hour.compareTo(b.hour);
        return a.minute.compareTo(b.minute);
      });
  }
}
