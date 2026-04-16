import 'package:uuid/uuid.dart';

enum FeederState { idle, dispensing, error, offline }

class FeederModel {
  final String id;
  final String name;
  final String location;
  final FeederState state;
  final double feedLevelPercentage;

  final String deviceId;
  final int lastAmountGrams;

  FeederModel({
    required this.id,
    required this.name,
    required this.location,
    required this.deviceId,
    this.state = FeederState.idle,
    this.feedLevelPercentage = 100.0,
    this.lastAmountGrams = 500,
  });

  FeederModel copyWith({
    String? id,
    String? name,
    String? location,
    String? deviceId,
    FeederState? state,
    double? feedLevelPercentage,
    int? lastAmountGrams,
  }) {
    return FeederModel(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      deviceId: deviceId ?? this.deviceId,
      state: state ?? this.state,
      feedLevelPercentage: feedLevelPercentage ?? this.feedLevelPercentage,
      lastAmountGrams: lastAmountGrams ?? this.lastAmountGrams,
    );
  }

  factory FeederModel.create({
    required String name,
    required String location,
    required String deviceId,
  }) {
    return FeederModel(
      id: const Uuid().v4(),
      name: name,
      location: location,
      deviceId: deviceId,
    );
  }

  factory FeederModel.fromJson(Map<String, dynamic> json) {
    FeederState fs = FeederState.idle;
    if (json['state'] == 'dispensing') fs = FeederState.dispensing;
    if (json['state'] == 'error') fs = FeederState.error;
    if (json['state'] == 'offline') fs = FeederState.offline;

    return FeederModel(
      id: json['id'] as String,
      name: json['name'] as String,
      location: json['location'] as String,
      deviceId: json['deviceId'] as String? ?? 'default',
      state: fs,
      feedLevelPercentage:
          (json['feedLevelPercentage'] as num?)?.toDouble() ?? 100.0,
      lastAmountGrams: (json['lastAmountGrams'] as num?)?.toInt() ?? 500,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'deviceId': deviceId,
      'state': state.name,
      'feedLevelPercentage': feedLevelPercentage,
      'lastAmountGrams': lastAmountGrams,
    };
  }
}
