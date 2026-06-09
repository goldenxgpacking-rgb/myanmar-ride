import 'ride.dart';

/// Trip history model
class TripHistory {
  final String id;
  final String pickupAddress;
  final double pickupLat;
  final double pickupLng;
  final String dropoffAddress;
  final double dropoffLat;
  final double dropoffLng;
  final double distanceKm;
  final double fareKs;
  final String rideTypeName;
  final String driverName;
  final String vehiclePlate;
  final double driverRating;
  final String status; // completed, cancelled
  final DateTime completedAt;
  final int durationMinutes;

  const TripHistory({
    required this.id,
    required this.pickupAddress,
    required this.pickupLat,
    required this.pickupLng,
    required this.dropoffAddress,
    required this.dropoffLat,
    required this.dropoffLng,
    required this.distanceKm,
    required this.fareKs,
    required this.rideTypeName,
    required this.driverName,
    required this.vehiclePlate,
    required this.driverRating,
    required this.status,
    required this.completedAt,
    required this.durationMinutes,
  });

  String get fareDisplay => '${fareKs.toStringAsFixed(0)} Ks';
  String get distanceDisplay => '${distanceKm.toStringAsFixed(1)} km';
  String get timeDisplay => '$durationMinutes min';

  factory TripHistory.fromJson(Map<String, dynamic> json) => TripHistory(
    id: json['id'] as String,
    pickupAddress: json['pickupAddress'] as String,
    pickupLat: (json['pickupLat'] as num).toDouble(),
    pickupLng: (json['pickupLng'] as num).toDouble(),
    dropoffAddress: json['dropoffAddress'] as String,
    dropoffLat: (json['dropoffLat'] as num).toDouble(),
    dropoffLng: (json['dropoffLng'] as num).toDouble(),
    distanceKm: (json['distanceKm'] as num).toDouble(),
    fareKs: (json['fareKs'] as num).toDouble(),
    rideTypeName: json['rideTypeName'] as String,
    driverName: json['driverName'] as String,
    vehiclePlate: json['vehiclePlate'] as String,
    driverRating: (json['driverRating'] as num).toDouble(),
    status: json['status'] as String,
    completedAt: DateTime.parse(json['completedAt'] as String),
    durationMinutes: json['durationMinutes'] as int,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'pickupAddress': pickupAddress,
    'pickupLat': pickupLat,
    'pickupLng': pickupLng,
    'dropoffAddress': dropoffAddress,
    'dropoffLat': dropoffLat,
    'dropoffLng': dropoffLng,
    'distanceKm': distanceKm,
    'fareKs': fareKs,
    'rideTypeName': rideTypeName,
    'driverName': driverName,
    'vehiclePlate': vehiclePlate,
    'driverRating': driverRating,
    'status': status,
    'completedAt': completedAt.toIso8601String(),
    'durationMinutes': durationMinutes,
  };
}