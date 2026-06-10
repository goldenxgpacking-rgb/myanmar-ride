import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import '../../models/driver_model.dart';
import '../../providers/driver_auth_provider.dart';
import '../../providers/driver_trip_provider.dart';
import '../../theme/app_theme.dart';

/// Driver home screen - shows online toggle, map area, and trip status
class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({super.key});

  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen> {
  GoogleMapController? _mapController;
  Position? _currentPosition;
  bool _locationPermissionGranted = false;

  @override
  void initState() {
    super.initState();
    _checkLocationPermission();
  }

  Future<void> _checkLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      // Handle the case where user permanently denied permissions
      return;
    }
    if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
      setState(() {
        _locationPermissionGranted = true;
      });
      _getCurrentLocation();
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _currentPosition = position;
      });
      if (_mapController != null) {
        _mapController!.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: LatLng(position.latitude, position.longitude),
              zoom: 15,
            ),
          ),
        );
      }
    } catch (e) {
      print('Error getting location: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<DriverAuthProvider>();
    final trip = context.watch<DriverTripProvider>();
    final driver = auth.currentDriver;

    if (driver == null) return const SizedBox.shrink();

    return Scaffold(
      backgroundColor: YTSTheme.background,
      body: Stack(
        children: [
          // Google Maps (top 60%)
          _locationPermissionGranted
              ? GoogleMap(
                  onMapCreated: (controller) {
                    setState(() {
                      _mapController = controller;
                    });
                    if (_currentPosition != null) {
                      controller.animateCamera(
                        CameraUpdate.newCameraPosition(
                          CameraPosition(
                            target: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
                            zoom: 15,
                          ),
                        ),
                      );
                    }
                  },
                  initialCameraPosition: CameraPosition(
                    target: _currentPosition != null
                        ? LatLng(_currentPosition!.latitude, _currentPosition!.longitude)
                        : const LatLng(16.8661, 96.1989), // Yangon default
                    zoom: 15,
                  ),
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  compassEnabled: false,
                )
              : Container(
                  color: Colors.grey[200],
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.location_off, size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 12),
                        Text('Location permission required', style: TextStyle(fontSize: 16, color: Colors.grey[500])),
                        Text('Please enable location access', style: TextStyle(fontSize: 12, color: Colors.grey[400])),
                      ],
                    ),
                  ),
                ),

          // Top bar - online status + info
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildTopBar(driver, auth, trip),
          ),

          // Bottom sheet - trip status or idle controls
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomSheet(trip, driver),
          ),

          // New ride request overlay
          if (trip.tripStatus == DriverTripStatus.newRide)
            _buildNewRideOverlay(trip),
        ],
      ),
    );
  }

  /// Top app bar with driver info and online toggle
  Widget _buildTopBar(DriverModel driver, DriverAuthProvider auth, DriverTripProvider trip) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            // Avatar + name
            CircleAvatar(
              radius: 22,
              backgroundColor: YTSTheme.primaryLight,
              child: Text(driver.name[0], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(driver.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
                  Row(children: [
                    Icon(Icons.star, size: 14, color: YTSTheme.accent),
                    const SizedBox(width: 2),
                    Text('${driver.ratingDisplay} · ${driver.totalTrips} trips', style: const TextStyle(fontSize: 11, color: Colors.white70)),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(4)),
                      child: Text(driver.vehiclePlate, style: const TextStyle(fontSize: 10, color: Colors.white)),
                    ),
                  ]),
                ],
              ),
            ),

            // Online toggle switch
            GestureDetector(
              onTap: () async {
                if (driver.isOnline && trip.tripStatus != DriverTripStatus.idle) return;
                await auth.toggleOnline();
                // Check updated state after toggle
                final updatedDriver = auth.currentDriver;
                if (updatedDriver != null && updatedDriver.isOnline) {
                  trip.driverId = updatedDriver.id;
                  trip.startSearching();
                } else {
                  trip.stopSearching();
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: driver.isOnline ? YTSTheme.primary : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: driver.isOnline ? YTSTheme.primary : Colors.grey[300]!),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: driver.isOnline ? Colors.greenAccent : Colors.grey,
                      shape: BoxShape.circle,
                      boxShadow: driver.isOnline ? [BoxShadow(color: Colors.greenAccent.withValues(alpha: 0.5), blurRadius: 4)] : null,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    driver.isOnline ? 'ONLINE' : 'OFFLINE',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: driver.isOnline ? Colors.white : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            ),
          ],
        ),
      ),
    );
  }

  /// Bottom sheet based on trip status
  Widget _buildBottomSheet(DriverTripProvider trip, DriverModel driver) {
    switch (trip.tripStatus) {
      case DriverTripStatus.idle:
        return _buildIdleCard(trip);
      case DriverTripStatus.accepted:
        return _buildAcceptedCard(trip);
      case DriverTripStatus.arrived:
        return _buildArrivedCard(trip);
      case DriverTripStatus.inProgress:
        return _buildInProgressCard(trip);
      case DriverTripStatus.completed:
        return _buildCompletedCard(trip);
      default:
        return _buildIdleCard(trip);
    }
  }

  /// Idle state card
  Widget _buildIdleCard(DriverTripProvider trip) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.drive_eta_outlined, size: 48, color: Colors.grey[300]),
          const SizedBox(height: 12),
          Text('You are offline', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[700])),
          const SizedBox(height: 6),
          Text('Go online to start receiving ride requests', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: Colors.grey[500])),
          const SizedBox(height: 16),
          if (trip.isSearchingForRides)
            Column(children: [
              const CircularProgressIndicator(strokeWidth: 2.5),
              const SizedBox(height: 10),
              Text('Looking for rides...', style: TextStyle(fontSize: 13, color: YTSTheme.primary, fontWeight: FontWeight.w600)),
            ]),
        ],
      ),
    );
  }

  /// Accepted state - heading to pickup
  Widget _buildAcceptedCard(DriverTripProvider trip) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 12)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(8)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(color: Colors.blue, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              const Text('Heading to Pickup', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.blue)),
            ]),
          ),
          const SizedBox(height: 16),

          // Pickup address
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(color: YTSTheme.primaryLight.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.person_pin_circle, size: 18, color: YTSTheme.primary),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(trip.pickupAddress ?? '', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600))),
          ]),
          const SizedBox(height: 4),

          // Divider line
          Padding(
            padding: const EdgeInsets.only(left: 15),
            child: SizedBox(
              height: 28,
              child: VerticalDivider(color: Colors.grey[300], thickness: 2),
            ),
          ),

          // Dropoff address
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(color: YTSTheme.danger.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.location_on, size: 18, color: YTSTheme.danger),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(trip.dropoffAddress ?? '', style: TextStyle(fontSize: 14, color: Colors.grey.shade600))),
          ]),

          const SizedBox(height: 16),

          // Trip info row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _infoChip(Icons.straighten, trip.distanceDisplay),
              _infoChip(Icons.access_time, '${trip.estimatedMinutes} min'),
              _infoChip(Icons.payments, trip.fareDisplay),
            ],
          ),

          const SizedBox(height: 16),

          // Arrived button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () => trip.markArrived(),
              style: ElevatedButton.styleFrom(
                backgroundColor: YTSTheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('I\'ve Arrived at Pickup', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  /// Arrived state - waiting for passenger
  Widget _buildArrivedCard(DriverTripProvider trip) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 12)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: Colors.orange[50], borderRadius: BorderRadius.circular(8)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(color: Colors.orange, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              const Text('Waiting for Passenger', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.orange)),
            ]),
          ),
          const SizedBox(height: 16),
          Row(children: [
            CircleAvatar(radius: 24, backgroundColor: YTSTheme.accent.withValues(alpha: 0.2), child: Icon(Icons.person, color: YTSTheme.accent)),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(trip.passengerName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text(trip.pickupAddress ?? '', style: TextStyle(fontSize: 13, color: Colors.grey[600])),
            ]),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => trip.cancelTrip('Passenger not found'),
                icon: const Icon(Icons.call, size: 18),
                label: const Text('Call Passenger'),
                style: OutlinedButton.styleFrom(foregroundColor: YTSTheme.textDark, side: BorderSide(color: Colors.grey[300]!)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: () => trip.startTrip(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: YTSTheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Start Trip', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  /// In progress - trip active
  Widget _buildInProgressCard(DriverTripProvider trip) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 12)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: YTSTheme.primaryLight.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const SizedBox(width: 8, height: 8, child: CircularProgressIndicator(strokeWidth: 2, color: YTSTheme.primary)),
              const SizedBox(width: 8),
              const Text('Trip in Progress', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: YTSTheme.primary)),
            ]),
          ),
          const SizedBox(height: 16),
          Row(children: [
            CircleAvatar(radius: 24, backgroundColor: YTSTheme.accent.withValues(alpha: 0.2), child: Icon(Icons.person, color: YTSTheme.accent)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(trip.passengerName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text('→ ${trip.dropoffAddress ?? ''}', style: TextStyle(fontSize: 13, color: Colors.grey[600]), maxLines: 1, overflow: TextOverflow.ellipsis),
            ])),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(trip.fareDisplay, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: YTSTheme.primary)),
              Text(trip.distanceDisplay, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
            ]),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.navigation, size: 18),
                label: const Text('Navigate'),
                style: OutlinedButton.styleFrom(foregroundColor: YTSTheme.primary, side: const BorderSide(color: YTSTheme.primary)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: () => trip.completeTrip(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: YTSTheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Complete Trip', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  /// Completed state
  Widget _buildCompletedCard(DriverTripProvider trip) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 12)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(color: Colors.green[50], shape: BoxShape.circle),
            child: const Icon(Icons.check_circle, size: 40, color: Colors.green),
          ),
          const SizedBox(height: 12),
          const Text('Trip Completed!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(trip.fareDisplay, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: YTSTheme.primary)),
          Text(trip.distanceDisplay, style: TextStyle(fontSize: 13, color: Colors.grey[500])),
        ],
      ),
    );
  }

  /// New ride request overlay (full screen modal-like)
  Widget _buildNewRideOverlay(DriverTripProvider trip) {
    return Container(
      color: Colors.black54,
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Row(children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(color: YTSTheme.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.notifications_active, color: YTSTheme.primary, size: 26),
                ),
                const SizedBox(width: 12),
                const Expanded(child: Text('New Ride Request!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
                // Timer animation
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 1.0, end: 0.0),
                  duration: const Duration(seconds: 15),
                  builder: (context, value, _) => SizedBox(
                    width: 36,
                    height: 36,
                    child: CircularProgressIndicator(value: value, strokeWidth: 3, color: YTSTheme.danger),
                  ),
                ),
              ]),
              const SizedBox(height: 20),

              // Route info
              _routeRow(Icons.person_pin_circle, trip.pickupAddress ?? 'Pickup location', isPickup: true),
              const SizedBox(height: 4),
              Padding(padding: const EdgeInsets.only(left: 15), child: SizedBox(height: 24, child: VerticalDivider(color: Colors.grey[300], thickness: 2))),
              _routeRow(Icons.location_on, trip.dropoffAddress ?? 'Dropoff location', isPickup: false),
              const SizedBox(height: 16),

              // Info chips
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _overlayInfoChip(Icons.straighten, trip.distanceDisplay),
                  _overlayInfoChip(Icons.access_time, '${trip.estimatedMinutes} min'),
                  _overlayInfoChip(Icons.payments, trip.fareDisplay),
                ],
              ),
              const SizedBox(height: 20),

              // Action buttons
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => trip.declineRide(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text('Decline', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () => trip.acceptRide(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: YTSTheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text('Accept Ride', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _routeRow(IconData icon, String text, {required bool isPickup}) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: isPickup ? YTSTheme.primaryLight.withValues(alpha: 0.15) : YTSTheme.danger.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 17, color: isPickup ? YTSTheme.primary : YTSTheme.danger),
      ),
      const SizedBox(width: 10),
      Expanded(child: Text(text, style: TextStyle(fontSize: 14, fontWeight: isPickup ? FontWeight.w600 : FontWeight.normal, color: isPickup ? YTSTheme.textDark : Colors.grey[600]))),
    ]);
  }

  Widget _infoChip(IconData icon, String text) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 16, color: Colors.grey[600]),
      const SizedBox(width: 4),
      Text(text, style: TextStyle(fontSize: 13, color: Colors.grey[700], fontWeight: FontWeight.w500)),
    ]);
  }

  Widget _overlayInfoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 16, color: YTSTheme.textGray),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}
