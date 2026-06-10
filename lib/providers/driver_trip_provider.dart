import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/driver_model.dart';
import '../services/api_service.dart';

/// Driver trip provider - manages driver trip state with backend integration
class DriverTripProvider extends ChangeNotifier {
  DriverTripStatus _tripStatus = DriverTripStatus.idle;
  DriverTripStatus get tripStatus => _tripStatus;

  // Current ride info (from backend)
  String? _pickupAddress;
  String? _dropoffAddress;
  String _passengerName = 'Passenger';
  double _fareAmount = 0;
  double _distanceKm = 0;
  int _estimatedMinutes = 0;
  String? _currentRideId; // backend ride ID

  String? get pickupAddress => _pickupAddress;
  String? get dropoffAddress => _dropoffAddress;
  String get passengerName => _passengerName;
  double get fareAmount => _fareAmount;
  double get distanceKm => _distanceKm;
  int get estimatedMinutes => _estimatedMinutes;
  String? get currentRideId => _currentRideId;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Timer? _pollTimer;
  bool _isSearchingForRides = false;
  bool get isSearchingForRides => _isSearchingForRides;

  List<Map<String, dynamic>> _availableRides = [];
  List<Map<String, dynamic>> get availableRides => _availableRides;

  String? _driverId;
  set driverId(String? id) => _driverId = id;

  /// Start searching for rides - polls backend for available rides
  void startSearching() {
    if (_tripStatus != DriverTripStatus.idle) return;

    _tripStatus = DriverTripStatus.idle;
    _isSearchingForRides = true;
    notifyListeners();

    // Poll backend every 3 seconds for new ride requests
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      _pollAvailableRides();
    });
    // Also poll immediately
    _pollAvailableRides();
  }

  void stopSearching() {
    _isSearchingForRides = false;
    _pollTimer?.cancel();
    _pollTimer = null;
    notifyListeners();
  }

  /// Poll backend for available rides
  Future<void> _pollAvailableRides() async {
    if (!_isSearchingForRides) return;
    if (_tripStatus != DriverTripStatus.idle) return; // already on a ride

    try {
      final result = await ApiService.get('/api/rides/available');

      if (result['success'] == true) {
        final rides = result['rides'] as List<dynamic>? ?? [];
        if (rides.isNotEmpty && _tripStatus == DriverTripStatus.idle) {
          // Take the first available ride
          final ride = rides[0] as Map<String, dynamic>;
          _onNewRideFromBackend(ride);
        }
      }
    } catch (e) {
      debugPrint('Poll error: $e');
    }
  }

  /// Process a new ride from backend
  void _onNewRideFromBackend(Map<String, dynamic> ride) {
    _currentRideId = ride['id']?.toString();
    _pickupAddress = ride['pickup_address']?.toString();
    _dropoffAddress = ride['dest_address']?.toString();
    _passengerName = ride['passenger_id']?.toString() ?? 'Passenger';
    _fareAmount = (ride['price'] as num?)?.toDouble() ?? 0;
    _distanceKm = (ride['distance'] as num?)?.toDouble() ?? 0;
    _estimatedMinutes = (ride['duration'] as num?)?.toInt() ?? 0;

    _tripStatus = DriverTripStatus.newRide;
    _isSearchingForRides = false;
    _pollTimer?.cancel();
    debugPrint('🚕 New ride request from backend: $_pickupAddress → $_dropoffAddress');
    notifyListeners();
  }

  /// Accept the current ride request
  Future<void> acceptRide() async {
    if (_currentRideId == null || _driverId == null) return;

    _tripStatus = DriverTripStatus.accepted;
    notifyListeners();

    try {
      await ApiService.post('/api/rides/$_currentRideId/accept', {
        'driver_id': _driverId,
      });
      debugPrint('✅ Ride accepted via backend');
    } catch (e) {
      debugPrint('acceptRide API error: $e');
    }
  }

  /// Decline/ignore the ride request
  void declineRide() {
    _tripStatus = DriverTripStatus.idle;
    _currentRideId = null;
    _pickupAddress = null;
    _dropoffAddress = null;
    debugPrint('❌ Ride declined');
    notifyListeners();

    // Resume searching
    _isSearchingForRides = true;
    startSearching();
  }

  /// Mark as arrived at pickup location
  void markArrived() {
    _tripStatus = DriverTripStatus.arrived;
    debugPrint('📍 Arrived at pickup location');
    notifyListeners();
  }

  /// Start trip (passenger in car)
  void startTrip() {
    _tripStatus = DriverTripStatus.inProgress;
    debugPrint('🚗 Trip started');
    notifyListeners();
  }

  /// Complete trip - calls backend
  Future<void> completeTrip() async {
    _tripStatus = DriverTripStatus.completed;
    notifyListeners();

    if (_currentRideId != null) {
      try {
        await ApiService.post('/api/rides/$_currentRideId/complete', {
          'rating': 5,
        });
        debugPrint('✅ Trip completed via backend! Fare: Ks ${_fareAmount.toStringAsFixed(0)}');
      } catch (e) {
        debugPrint('completeTrip API error: $e');
      }
    }

    // Auto reset to idle after showing completion briefly
    Future.delayed(const Duration(seconds: 3), () {
      resetToIdle();
    });
  }

  /// Cancel trip
  void cancelTrip(String reason) {
    _tripStatus = DriverTripStatus.cancelled;
    _errorMessage = reason;
    debugPrint('⛔ Trip cancelled: $reason');
    notifyListeners();

    Future.delayed(const Duration(seconds: 2), () {
      resetToIdle();
    });
  }

  /// Reset to idle state
  void resetToIdle() {
    _tripStatus = DriverTripStatus.idle;
    _currentRideId = null;
    _pickupAddress = null;
    _dropoffAddress = null;
    _passengerName = 'Passenger';
    _fareAmount = 0;
    _distanceKm = 0;
    _estimatedMinutes = 0;
    _errorMessage = null;
    notifyListeners();

    if (_isSearchingForRides) {
      startSearching();
    }
  }

  String get fareDisplay => 'Ks ${_fareAmount.toStringAsFixed(0)}';
  String get distanceDisplay => '${_distanceKm.toStringAsFixed(1)} km';

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }
}
