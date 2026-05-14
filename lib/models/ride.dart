import 'ride_type.dart';

enum RideStatus { idle, selecting, searching, driverFound, inProgress, completed, cancelled }

class Ride {
  final String id;
  final String pickupAddress;
  final String dropoffAddress;
  final double pickupLat;
  final double pickupLng;
  final double dropoffLat;
  final double dropoffLng;
  final RideType rideType;
  final double estimatedFare;
  final double estimatedDistanceKm;
  final int estimatedMinutes;
  final RideStatus status;
  final String? driverName;
  final String? driverPhone;
  final String? vehiclePlate;
  final int? driverRating;

  const Ride({
    required this.id,
    required this.pickupAddress,
    required this.dropoffAddress,
    required this.pickupLat,
    required this.pickupLng,
    required this.dropoffLat,
    required this.dropoffLng,
    required this.rideType,
    required this.estimatedFare,
    required this.estimatedDistanceKm,
    required this.estimatedMinutes,
    this.status = RideStatus.idle,
    this.driverName,
    this.driverPhone,
    this.vehiclePlate,
    this.driverRating,
  });

  Ride copyWith({
    RideStatus? status,
    String? driverName,
    String? driverPhone,
    String? vehiclePlate,
    int? driverRating,
  }) {
    return Ride(
      id: id,
      pickupAddress: pickupAddress,
      dropoffAddress: dropoffAddress,
      pickupLat: pickupLat,
      pickupLng: pickupLng,
      dropoffLat: dropoffLat,
      dropoffLng: dropoffLng,
      rideType: rideType,
      estimatedFare: estimatedFare,
      estimatedDistanceKm: estimatedDistanceKm,
      estimatedMinutes: estimatedMinutes,
      status: status ?? this.status,
      driverName: driverName ?? this.driverName,
      driverPhone: driverPhone ?? this.driverPhone,
      vehiclePlate: vehiclePlate ?? this.vehiclePlate,
      driverRating: driverRating ?? this.driverRating,
    );
  }

  String get fareDisplay => 'Ks ${estimatedFare.toStringAsFixed(0)}';
  String get distanceDisplay => '${estimatedDistanceKm.toStringAsFixed(1)} km';
  String get timeDisplay => '$estimatedMinutes min';
}
