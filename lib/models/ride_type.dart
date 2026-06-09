class RideType {
  final String id;
  final String nameEn;
  final String icon;
  final double pricePerKm;
  final double baseFare;
  final int etaMinutes;

  const RideType({
    required this.id,
    required this.nameEn,
    required this.icon,
    required this.pricePerKm,
    required this.baseFare,
    required this.etaMinutes,
  });

  String get displayName => nameEn;

  double estimateFare(double distanceKm) {
    return baseFare + (distanceKm * pricePerKm);
  }

  static const List<RideType> available = [
    RideType(
      id: 'car',
      nameEn: 'Car',
      icon: '🚗',
      pricePerKm: 1300,
      baseFare: 3000,
      etaMinutes: 5,
    ),
  ];
}
