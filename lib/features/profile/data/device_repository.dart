import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final deviceRepositoryProvider = Provider((ref) => DeviceRepository());

final registeredDevicesProvider =
    StateNotifierProvider<DeviceNotifier, List<String>>((ref) {
      return DeviceNotifier(ref.watch(deviceRepositoryProvider));
    });

class DeviceRepository {
  static const _key = 'registered_devices';

  Future<List<String>> getDevices() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? [];
  }

  Future<void> addDevice(String deviceId) async {
    final prefs = await SharedPreferences.getInstance();
    final devices = await getDevices();
    if (!devices.contains(deviceId)) {
      devices.add(deviceId);
      await prefs.setStringList(_key, devices);
    }
  }

  Future<void> removeDevice(String deviceId) async {
    final prefs = await SharedPreferences.getInstance();
    final devices = await getDevices();
    devices.remove(deviceId);
    await prefs.setStringList(_key, devices);
  }
}

class DeviceNotifier extends StateNotifier<List<String>> {
  final DeviceRepository _repo;

  DeviceNotifier(this._repo) : super([]) {
    _load();
  }

  Future<void> _load() async {
    state = await _repo.getDevices();
  }

  Future<void> addDevice(String deviceId) async {
    await _repo.addDevice(deviceId);
    state = await _repo.getDevices();
  }

  Future<void> removeDevice(String deviceId) async {
    await _repo.removeDevice(deviceId);
    state = await _repo.getDevices();
  }
}
