import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/feeder_model.dart';
import '../../auth/data/auth_repository.dart';

final feedersProvider =
    StateNotifierProvider<FeederNotifier, List<FeederModel>>((ref) {
      final user = ref.watch(authStateProvider).valueOrNull;
      final notifier = FeederNotifier(user?.uid);
      ref.onDispose(() => notifier.dispose());
      return notifier;
    });

class FeederNotifier extends StateNotifier<List<FeederModel>> {
  final String? _userId;
  final _db = FirebaseFirestore.instance;
  final List<StreamSubscription> _subscriptions = [];

  FeederNotifier(this._userId) : super([]) {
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
        .collection('feeders')
        .where('ownerId', isEqualTo: _userId)
        .snapshots()
        .listen((snapshot) {
          final List<FeederModel> feeders = snapshot.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return FeederModel.fromJson(data);
          }).toList();
          state = feeders;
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

  // Helper to re-fetch if needed (though streams should handle it)
  Future<void> refresh() async {
    _initRealtimeListeners();
  }

  Future<void> addFeeder(String name, String location, String deviceId) async {
    if (_userId == null) return;

    try {
      await _db.collection('feeders').add({
        'name': name,
        'location': location,
        'deviceId': deviceId,
        'ownerId': _userId,
        'state': 'idle',
        'feedLevelPercentage': 100.0,
        'lastAmountGrams': 500,
        'createdAt': FieldValue.serverTimestamp(),
      });
      // The stream listener will automatically update the UI
    } catch (e) {
      print('Failed to add feeder to Firestore: $e');
      rethrow;
    }
  }

  Future<void> removeFeeder(String id) async {
    try {
      await _db.collection('feeders').doc(id).delete();

      // Also delete associated schedules (matching backend logic)
      final schedules = await _db
          .collection('schedules')
          .where('feederId', isEqualTo: id)
          .get();

      final batch = _db.batch();
      for (var doc in schedules.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
      // UI updates via stream
    } catch (e) {
      print('Failed to remove feeder from Firestore: $e');
    }
  }

  Future<void> dispenseGlobal() async {
    for (final feeder in state) {
      dispenseSingle(feeder.id, feeder.lastAmountGrams);
    }
  }

  Future<void> dispenseSingle(String id, int amountGrams) async {
    try {
      await _db.collection('feeders').doc(id).update({
        'state': 'dispensing',
        'lastAmountGrams': amountGrams,
      });

      // Simulation of dispensing progress or completion
      final durationSeconds = (amountGrams / 100.0).ceil();
      Future.delayed(Duration(seconds: durationSeconds), () async {
        await _db.collection('feeders').doc(id).update({'state': 'idle'});
      });
    } catch (e) {
      print('Failed to dispense via Firestore: $e');
    }
  }

  Future<void> updateFeederAmount(String id, int amountGrams) async {
    try {
      await _db.collection('feeders').doc(id).update({
        'lastAmountGrams': amountGrams,
      });
    } catch (e) {
      print('Failed to update feeder amount in Firestore: $e');
      rethrow;
    }
  }
}
