import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geolocator/geolocator.dart';
import '../theme/app_theme.dart';
import '../models/ride.dart';
import '../models/ride_type.dart';
import '../providers/ride_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/trip_history_provider.dart';
import '../models/trip_history.dart';
import 'trip_history_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedRating = 5;
  String _selectedPayment = 'cash';
  GoogleMapController? _mapController;
  final _dropoffController = TextEditingController();
  bool _mapReady = false;
  int _currentIndex = 0;

  // Yangon center
  static const LatLng _yangonCenter = LatLng(16.8661, 96.1951);
  LatLng _currentPosition = _yangonCenter;

  // Popular destinations in Yangon
  static const List<_Destination> _popularDestinations = [
    _Destination('Sule Pagoda', 16.8787, 96.1987),
    _Destination('Shwedagon Pagoda', 16.7997, 96.1604),
    _Destination('Inya Lake', 16.8544, 96.1604),
    _Destination('Bogyoke Market', 16.8736, 96.1936),
    _Destination('Yangon Airport', 16.9036, 96.1335),
    _Destination('China Town', 16.8706, 96.1934),
    _Destination('Kandawgyi Lake', 16.8356, 96.1756),
    _Destination('Aung San Stadium', 16.8621, 96.2011),
  ];

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _dropoffController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) return;

      Position pos = await Geolocator.getCurrentPosition();
      setState(() {
        _currentPosition = LatLng(pos.latitude, pos.longitude);
      });

      final provider = context.read<RideProvider>();
      provider.setPickup('My Location', pos.latitude, pos.longitude);

      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(_currentPosition, 15),
      );
    } catch (e) {
      debugPrint('Location error: $e');
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    setState(() => _mapReady = true);
  }

  void _selectDestination(_Destination dest) {
    final provider = context.read<RideProvider>();
    provider.setDropoff(dest.nameEn, dest.lat, dest.lng);
    _dropoffController.text = dest.nameEn;

    _mapController?.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(
            _currentPosition.latitude < dest.lat ? _currentPosition.latitude : dest.lat,
            _currentPosition.longitude < dest.lng ? _currentPosition.longitude : dest.lng,
          ),
          northeast: LatLng(
            _currentPosition.latitude > dest.lat ? _currentPosition.latitude : dest.lat,
            _currentPosition.longitude > dest.lng ? _currentPosition.longitude : dest.lng,
          ),
        ),
        80,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          Consumer<RideProvider>(
            builder: (context, ride, _) {
          return Stack(
            children: [
              // â”€â”€ Map Layer â”€â”€
              GoogleMap(
                onMapCreated: _onMapCreated,
                initialCameraPosition: const CameraPosition(
                  target: _yangonCenter,
                  zoom: 14,
                ),
                myLocationEnabled: true,
                myLocationButtonEnabled: true,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
                markers: _buildMarkers(ride),
                polylines: _buildPolylines(ride),
              ),

              // â”€â”€ Top Bar â”€â”€
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: _buildTopBar(ride),
              ),

              // â”€â”€ Bottom Panel â”€â”€
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: _buildBottomPanel(ride),
              ),
            ],
          );
        },
      ),
          const TripHistoryScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: YTSTheme.primary,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Trips'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  // â”€â”€â”€ Markers â”€â”€â”€
  Set<Marker> _buildMarkers(RideProvider ride) {
    final markers = <Marker>{};
    markers.add(Marker(
      markerId: const MarkerId('pickup'),
      position: LatLng(ride.pickupLat, ride.pickupLng),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      infoWindow: const InfoWindow(title: 'Pickup'),
    ));
    if (ride.dropoffAddress.isNotEmpty) {
      markers.add(Marker(
        markerId: const MarkerId('dropoff'),
        position: LatLng(ride.dropoffLat, ride.dropoffLng),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: const InfoWindow(title: 'Drop-off'),
      ));
    }
    return markers;
  }

  // â”€â”€â”€ Polylines â”€â”€â”€
  Set<Polyline> _buildPolylines(RideProvider ride) {
    if (ride.dropoffAddress.isEmpty) return {};
    return {
      Polyline(
        polylineId: const PolylineId('route'),
        points: [
          LatLng(ride.pickupLat, ride.pickupLng),
          LatLng(ride.dropoffLat, ride.dropoffLng),
        ],
        color: YTSTheme.primary,
        width: 4,
        patterns: [PatternItem.dash(20), PatternItem.gap(10)],
      ),
    };
  }

  // â”€â”€â”€ Top Bar â”€â”€â”€
  Widget _buildTopBar(RideProvider ride) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 2)),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: YTSTheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.local_taxi, color: YTSTheme.primary, size: 24),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('YTS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: YTSTheme.primary)),
                Text('Yangon Taxi Service', style: TextStyle(fontSize: 11, color: YTSTheme.textGray)),
              ],
            ),
            const Spacer(),
            _buildStatusChip(ride),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(RideProvider ride) {
    Color color;
    String text;
    final s = ride.status;
    if (s == RideStatus.idle) { color = Colors.grey; text = 'Ready'; }
    else if (s == RideStatus.selecting) { color = YTSTheme.accent; text = 'Selecting'; }
    else if (s == RideStatus.searching) { color = Colors.orange; text = 'Finding...'; }
    else if (s == RideStatus.driverFound) { color = YTSTheme.primaryLight; text = 'Driver found'; }
    else if (s == RideStatus.inProgress) { color = YTSTheme.primary; text = 'On ride'; }
    else if (s == RideStatus.completed) { color = YTSTheme.primary; text = 'Done'; }
    else { color = YTSTheme.danger; text = 'Cancelled'; }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }

  // â”€â”€â”€ Bottom Panel â”€â”€â”€
  Widget _buildBottomPanel(RideProvider ride) {
    if (ride.status == RideStatus.driverFound) return _buildDriverFoundPanel(ride);
    if (ride.status == RideStatus.inProgress) return _buildRideInProgressPanel(ride);

    return Container(
      constraints: BoxConstraints(
        maxHeight: ride.dropoffAddress.isNotEmpty
            ? MediaQuery.of(context).size.height * 0.55
            : MediaQuery.of(context).size.height * 0.42,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, -2))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 10),
            width: 40, height: 4,
            decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
          ),
          Flexible(child: _buildPanelContent(ride)),
        ],
      ),
    );
  }

  Widget _buildPanelContent(RideProvider ride) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // â”€â”€ Where to? â”€â”€
          const Text('Where to?', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),

          // Pickup
          _buildLocationRow(
            icon: Icons.my_location,
            color: YTSTheme.primaryLight,
            label: ride.pickupAddress.isEmpty ? 'Current Location' : ride.pickupAddress,
            isBold: false,
          ),
          const SizedBox(height: 4),

          // Dotted line
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: SizedBox(
              height: 20,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(3, (_) => Container(
                  width: 4, height: 4,
                  decoration: const BoxDecoration(color: Colors.grey, shape: BoxShape.circle),
                )),
              ),
            ),
          ),
          const SizedBox(height: 4),

          // Drop-off input
          _buildLocationRow(
            icon: Icons.location_on,
            color: YTSTheme.danger,
            label: ride.dropoffAddress.isEmpty ? 'Enter destination' : ride.dropoffAddress,
            isBold: true,
            onTap: () => _showDestinationPicker(),
          ),
          const SizedBox(height: 16),

          // â”€â”€ Popular destinations â”€â”€
          const Text('Popular Destinations', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: YTSTheme.textGray)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: _popularDestinations.map((d) => ActionChip(
              avatar: const Icon(Icons.place, size: 16, color: YTSTheme.primary),
              label: Text(d.nameEn, style: const TextStyle(fontSize: 12)),
              onPressed: () => _selectDestination(d),
            )).toList(),
          ),

          // â”€â”€ Ride Type & Fare (if destination selected) â”€â”€
          if (ride.dropoffAddress.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildRideTypeSelector(ride),
            const SizedBox(height: 12),
            _buildFareEstimate(ride),
            const SizedBox(height: 16),
            _buildRequestButton(ride),
          ],
        ],
      ),
    );
  }

  Widget _buildLocationRow({required IconData icon, required Color color, required String label, required bool isBold, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
                  color: isBold ? YTSTheme.textDark : YTSTheme.textGray,
                ),
              ),
            ),
            if (onTap != null) const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
          ],
        ),
      ),
    );
  }

  // â”€â”€â”€ Ride Type Selector â”€â”€â”€
  Widget _buildRideTypeSelector(RideProvider ride) {
    return Row(
      children: RideType.available.map((type) {
        final selected = ride.selectedRideType.id == type.id;
        return Expanded(
          child: GestureDetector(
            onTap: () => ride.selectRideType(type),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
              decoration: BoxDecoration(
                color: selected ? YTSTheme.primary.withValues(alpha: 0.1) : Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: selected ? YTSTheme.primary : Colors.grey[300]!),
              ),
              child: Column(
                children: [
                  Text(type.icon, style: const TextStyle(fontSize: 24)),
                  const SizedBox(height: 4),
                  Text(type.nameEn, style: TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w600,
                    color: selected ? YTSTheme.primary : YTSTheme.textDark,
                  )),
                  Text(type.nameEn, style: TextStyle(
                    fontSize: 10, color: selected ? YTSTheme.primary : YTSTheme.textGray,
                  )),
                  const SizedBox(height: 2),
                  Text('ETA ${type.etaMinutes}m', style: TextStyle(
                    fontSize: 10, color: selected ? YTSTheme.primaryLight : YTSTheme.textGray,
                  )),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // â”€â”€â”€ Fare Estimate â”€â”€â”€
  Widget _buildFareEstimate(RideProvider ride) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: YTSTheme.accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: YTSTheme.accent.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Estimated Fare', style: TextStyle(fontSize: 12, color: YTSTheme.textGray)),
              Text('Ks ${ride.estimatedFare.toStringAsFixed(0)}', style: const TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold, color: YTSTheme.primary,
              )),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${ride.estimatedDistanceKm.toStringAsFixed(1)} km', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              Text('~${(ride.estimatedDistanceKm * 3).round()} min', style: const TextStyle(fontSize: 12, color: YTSTheme.textGray)),
            ],
          ),
        ],
      ),
    );
  }

  // â”€â”€â”€ Request Button â”€â”€â”€
  Widget _buildRequestButton(RideProvider ride) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: ride.isLoading ? null : () => ride.requestRide(context.read<AuthProvider>().currentUser?.id ?? ''),
        style: ElevatedButton.styleFrom(
          backgroundColor: YTSTheme.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: ride.isLoading
            ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
            : const Text('Request Ride', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }

  // â”€â”€â”€ Driver Found Panel â”€â”€â”€
  Widget _buildDriverFoundPanel(RideProvider ride) {
    final r = ride.currentRide!;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, -2))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          Row(
            children: [
              const CircleAvatar(radius: 28, backgroundColor: YTSTheme.primaryLight, child: Icon(Icons.person, color: Colors.white, size: 28)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.driverName ?? 'Driver', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text(r.vehiclePlate ?? '', style: const TextStyle(fontSize: 13, color: YTSTheme.textGray)),
                    Row(
                      children: [
                        ...List.generate(5, (i) => Icon(
                          Icons.star, size: 16,
                          color: i < (r.driverRating ?? 0) ? YTSTheme.accent : Colors.grey[300],
                        )),
                        const SizedBox(width: 4),
                        Text('${r.driverRating ?? 0}.0', style: const TextStyle(fontSize: 12, color: YTSTheme.textGray)),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(r.fareDisplay, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: YTSTheme.primary)),
                  Text(r.distanceDisplay, style: const TextStyle(fontSize: 12, color: YTSTheme.textGray)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => ride.cancelRide(),
                  icon: const Icon(Icons.close),
                  label: const Text('Cancel'),
                  style: OutlinedButton.styleFrom(foregroundColor: YTSTheme.danger, side: const BorderSide(color: YTSTheme.danger)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => ride.startRide(),
                  icon: const Icon(Icons.directions_car),
                  label: const Text('Start Ride'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Call driver button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {}, // TODO: launch phone call
              icon: const Icon(Icons.phone),
              label: Text('Call ${r.driverPhone ?? ""}'),
              style: OutlinedButton.styleFrom(foregroundColor: YTSTheme.primaryLight),
            ),
          ),
        ],
      ),
    );
  }

  // â”€â”€â”€ Ride In Progress Panel â”€â”€â”€
  Widget _buildRideInProgressPanel(RideProvider ride) {
    final r = ride.currentRide!;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
      decoration: const BoxDecoration(
        color: YTSTheme.primary,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white30, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          const Text('Ride in Progress', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _rideInfoChip(Icons.person, r.driverName ?? 'Driver'),
              _rideInfoChip(Icons.directions_car, r.vehiclePlate ?? ''),
              _rideInfoChip(Icons.payments_outlined, r.fareDisplay),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                ride.completeRide(5);
                _showRideCompleteDialog(ride);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: YTSTheme.primary),
              child: const Text('Complete Ride', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rideInfoChip(IconData icon, String text) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(height: 4),
        Text(text, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }

  // â”€â”€â”€ Destination Picker â”€â”€â”€
  void _showDestinationPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(ctx).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _dropoffController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Search destination',
                  prefixIcon: const Icon(Icons.search, color: YTSTheme.primary),
                  suffixIcon: _dropoffController.text.isNotEmpty
                      ? IconButton(icon: const Icon(Icons.clear), onPressed: () => _dropoffController.clear())
                      : null,
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Row(children: [
                Icon(Icons.star, color: YTSTheme.accent, size: 16),
                SizedBox(width: 6),
                Text('Popular Destinations', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              ]),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                children: _popularDestinations.map((d) => ListTile(
                  leading: const Icon(Icons.place, color: YTSTheme.danger),
                  title: Text(d.nameEn),
                  subtitle: Text(d.nameEn, style: const TextStyle(fontSize: 12)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pop(ctx);
                    _selectDestination(d);
                  },
                )).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // â”€â”€â”€ Ride Complete Dialog â”€â”€â”€

  void _showRideCompleteDialog(RideProvider ride) {
    _selectedRating = 5;
    _selectedPayment = 'cash';
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final r = ride.currentRide;
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Center(child: Text('Ride Complete!', style: TextStyle(color: YTSTheme.primary, fontSize: 20))),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Thank you for riding with YTS!', style: TextStyle(color: YTSTheme.textGray)),
                  const SizedBox(height: 16),
                  // Fare display
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: YTSTheme.primaryLight.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Text(r?.fareDisplay ?? '', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: YTSTheme.primary)),
                        const SizedBox(height: 4),
                        Text('${r?.distanceDisplay ?? ""} • ${r?.timeDisplay ?? ""}', style: TextStyle(fontSize: 13, color: YTSTheme.textGray)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Payment selection
                  const Text('Payment Method', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setDialogState(() => _selectedPayment = 'cash'),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _selectedPayment == 'cash' ? YTSTheme.primary : Colors.grey[100],
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: _selectedPayment == 'cash' ? YTSTheme.primary : Colors.grey[300]!),
                            ),
                            child: Column(
                              children: [
                                Icon(Icons.money, color: _selectedPayment == 'cash' ? Colors.white : YTSTheme.textGray, size: 28),
                                const SizedBox(height: 4),
                                Text('Cash', style: TextStyle(color: _selectedPayment == 'cash' ? Colors.white : YTSTheme.textGray, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setDialogState(() => _selectedPayment = 'card'),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _selectedPayment == 'card' ? YTSTheme.primary : Colors.grey[100],
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: _selectedPayment == 'card' ? YTSTheme.primary : Colors.grey[300]!),
                            ),
                            child: Column(
                              children: [
                                Icon(Icons.credit_card, color: _selectedPayment == 'card' ? Colors.white : YTSTheme.textGray, size: 28),
                                const SizedBox(height: 4),
                                Text('Card', style: TextStyle(color: _selectedPayment == 'card' ? Colors.white : YTSTheme.textGray, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Rating
                  const Text('Rate your driver', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (i) => IconButton(
                      icon: Icon(
                        i < _selectedRating ? Icons.star : Icons.star_border,
                        color: i < _selectedRating ? YTSTheme.accent : Colors.grey[400],
                        size: 36,
                      ),
                      onPressed: () => setDialogState(() => _selectedRating = i + 1),
                    )),
                  ),
                  Text(
                    ['Terrible', 'Bad', 'Okay', 'Good', 'Great'][_selectedRating - 1],
                    style: TextStyle(fontSize: 13, color: YTSTheme.textGray),
                  ),
                ],
              ),
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    // Save trip to history
                    if (r != null) {
                      final historyProvider = context.read<TripHistoryProvider>();
                      historyProvider.addTrip(TripHistory(
                        id: 'trip_${DateTime.now().millisecondsSinceEpoch}',
                        pickupAddress: r.pickupAddress,
                        pickupLat: r.pickupLat,
                        pickupLng: r.pickupLng,
                        dropoffAddress: r.dropoffAddress,
                        dropoffLat: r.dropoffLat,
                        dropoffLng: r.dropoffLng,
                        distanceKm: r.estimatedDistanceKm,
                        fareKs: r.estimatedFare,
                        rideTypeName: r.rideType.nameEn,
                        driverName: r.driverName ?? 'Driver',
                        vehiclePlate: r.vehiclePlate ?? '',
                        driverRating: _selectedRating.toDouble(),
                        status: 'completed',
                        completedAt: DateTime.now(),
                        durationMinutes: r.estimatedMinutes,
                      ));
                    }
                    ride.reset();
                    _dropoffController.clear();
                    Navigator.pop(ctx);
                    
                    // Show payment confirmation
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(_selectedPayment == 'cash' 
                          ? 'Please pay the driver in cash' 
                          : 'Payment completed via card'),
                        backgroundColor: YTSTheme.primary,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: YTSTheme.primary),
                  child: const Text('Done', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}


// â”€â”€â”€ Destination Model â”€â”€â”€
class _Destination {
  final String nameEn;
  final double lat;
  final double lng;
  const _Destination(this.nameEn, this.lat, this.lng);
}





