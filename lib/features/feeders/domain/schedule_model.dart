import 'package:uuid/uuid.dart';

class ScheduleModel {
  final String id;
  final String feederId;
  final String name;
  final String deviceId;
  final int hour;
  final int minute;
  final bool isEnabled;

  final int amountGrams;

  ScheduleModel({
    required this.id,
    required this.feederId,
    required this.deviceId,
    required this.name,
    required this.hour,
    required this.minute,
    required this.amountGrams,
    this.isEnabled = true,
  });

  ScheduleModel copyWith({
    String? id,
    String? feederId,
    String? deviceId,
    String? name,
    int? hour,
    int? minute,
    int? amountGrams,
    bool? isEnabled,
  }) {
    return ScheduleModel(
      id: id ?? this.id,
      feederId: feederId ?? this.feederId,
      deviceId: deviceId ?? this.deviceId,
      name: name ?? this.name,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      amountGrams: amountGrams ?? this.amountGrams,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }

  factory ScheduleModel.create({
    required String feederId,
    required String deviceId,
    required String name,
    required int hour,
    required int minute,
    required int amountGrams,
  }) {
    return ScheduleModel(
      id: const Uuid().v4(),
      feederId: feederId,
      deviceId: deviceId,
      name: name,
      hour: hour,
      minute: minute,
      amountGrams: amountGrams,
    );
  }

  factory ScheduleModel.fromJson(Map<String, dynamic> json) {
    return ScheduleModel(
      id: json['id'] as String,
      feederId: json['feederId'] as String,
      deviceId: json['deviceId'] as String? ?? 'default',
      name: json['name'] as String,
      hour: (json['hour'] as num).toInt(),
      minute: (json['minute'] as num).toInt(),
      amountGrams: (json['amountGrams'] as num).toInt(),
      isEnabled: json['isEnabled'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'feederId': feederId,
      'deviceId': deviceId,
      'name': name,
      'hour': hour,
      'minute': minute,
      'amountGrams': amountGrams,
      'isEnabled': isEnabled,
    };
  }
}
