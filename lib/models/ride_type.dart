class RideType {
  final String id;
  final String nameEn;
  final String nameMy;
  final String icon;
  final double pricePerKm;
  final double baseFare;
  final int etaMinutes;

  const RideType({
    required this.id,
    required this.nameEn,
    required this.nameMy,
    required this.icon,
    required this.pricePerKm,
    required this.baseFare,
    required this.etaMinutes,
  });

  String get displayName => '$nameEn ($nameMy)';

  double estimateFare(double distanceKm) {
    return baseFare + (distanceKm * pricePerKm);
  }

  static const List<RideType> available = [
    RideType(
      id: 'bike',
      nameEn: 'Bike',
      nameMy: 'ဆိုင်ကယ်',
      icon: '🏍️',
      pricePerKm: 150,
      baseFare: 500,
      etaMinutes: 3,
    ),
    RideType(
      id: 'car',
      nameEn: 'Car',
      nameMy: 'ကား',
      icon: '🚗',
      pricePerKm: 350,
      baseFare: 1500,
      etaMinutes: 5,
    ),
    RideType(
      id: 'van',
      nameEn: 'Van',
      nameMy: 'ဗန်',
      icon: '🚐',
      pricePerKm: 500,
      baseFare: 3000,
      etaMinutes: 8,
    ),
  ];
}
