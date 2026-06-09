import 'package:flutter/foundation.dart';

/// Driver model for driver-side authentication and profile
class DriverModel {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final String? avatarUrl;
  final String vehiclePlate;       // e.g., "7ရက်-1234"
  final String vehicleType;        // "Taxi", "SUV", "Sedan"
  final String vehicleColor;
  final double rating;
  final int totalTrips;
  final bool isOnline;
  final DateTime createdAt;

  const DriverModel({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.avatarUrl,
    required this.vehiclePlate,
    required this.vehicleType,
    required this.vehicleColor,
    this.rating = 4.8,
    this.totalTrips = 0,
    this.isOnline = false,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'phone': phone,
    'email': email,
    'avatarUrl': avatarUrl,
    'vehiclePlate': vehiclePlate,
    'vehicleType': vehicleType,
    'vehicleColor': vehicleColor,
    'rating': rating,
    'totalTrips': totalTrips,
    'isOnline': isOnline,
    'createdAt': createdAt.toIso8601String(),
  };

  factory DriverModel.fromJson(Map<String, dynamic> json) => DriverModel(
    id: json['id'] as String,
    name: json['name'] as String,
    phone: json['phone'] as String,
    email: json['email'] as String?,
    avatarUrl: json['avatarUrl'] as String?,
    vehiclePlate: json['vehiclePlate'] as String,
    vehicleType: json['vehicleType'] as String,
    vehicleColor: json['vehicleColor'] as String,
    rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
    totalTrips: json['totalTrips'] as int? ?? 0,
    isOnline: json['isOnline'] as bool? ?? false,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );

  DriverModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    String? avatarUrl,
    String? vehiclePlate,
    String? vehicleType,
    String? vehicleColor,
    double? rating,
    int? totalTrips,
    bool? isOnline,
    DateTime? createdAt,
  }) {
    return DriverModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      vehiclePlate: vehiclePlate ?? this.vehiclePlate,
      vehicleType: vehicleType ?? this.vehicleType,
      vehicleColor: vehicleColor ?? this.vehicleColor,
      rating: rating ?? this.rating,
      totalTrips: totalTrips ?? this.totalTrips,
      isOnline: isOnline ?? this.isOnline,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  String get ratingDisplay => rating.toStringAsFixed(1);
}

/// Driver trip status
enum DriverTripStatus {
  idle,           // 空闲，等待接单
  newRide,        // 新订单弹窗
  accepted,       // 已接单，前往乘客位置
  arrived,        // 已到达乘客位置
  inProgress,     // 行程中（乘客在车上）
  completed,      // 已完成
  cancelled,      // 已取消
}
