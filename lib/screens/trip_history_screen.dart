import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/trip_history_provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

class TripHistoryScreen extends StatefulWidget {
  const TripHistoryScreen({super.key});

  @override
  State<TripHistoryScreen> createState() => _TripHistoryScreenState();
}

class _TripHistoryScreenState extends State<TripHistoryScreen> {
  @override
  void initState() {
    super.initState();
    // Load mock history on first visit
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthProvider>().currentUser?.id ?? '';
      context.read<TripHistoryProvider>().fetchTrips(userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: YTSTheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('My Trips', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          Consumer<AuthProvider>(
            builder: (context, auth, _) => IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Logout',
              onPressed: () => _showLogoutDialog(auth),
            ),
          ),
        ],
      ),
      body: Consumer<TripHistoryProvider>(
        builder: (context, tripHistory, _) {
          if (tripHistory.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text('No trips yet', style: TextStyle(fontSize: 18, color: Colors.grey[500], fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text('Your completed rides will appear here', style: TextStyle(fontSize: 14, color: Colors.grey[400])),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: tripHistory.trips.length,
            itemBuilder: (context, index) {
              final trip = tripHistory.trips[index];
              return _buildTripCard(trip);
            },
          );
        },
      ),
    );
  }

  Widget _buildTripCard(trip) {
    final dateStr = _formatDate(trip.completedAt);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            decoration: BoxDecoration(
              color: YTSTheme.primary.withValues(alpha: 0.05),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 14, color: YTSTheme.textGray),
                    const SizedBox(width: 6),
                    Text(dateStr, style: const TextStyle(fontSize: 12, color: YTSTheme.textGray)),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: trip.status == 'completed' ? YTSTheme.primary.withValues(alpha: 0.1) : YTSTheme.danger.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    trip.status == 'completed' ? 'Completed' : 'Cancelled',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: trip.status == 'completed' ? YTSTheme.primary : YTSTheme.danger),
                  ),
                ),
              ],
            ),
          ),
          // Body
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Route
                Row(
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 12, height: 12,
                          decoration: BoxDecoration(color: YTSTheme.primary, shape: BoxShape.circle),
                        ),
                        Container(width: 2, height: 20, color: Colors.grey[300]),
                        Container(width: 12, height: 12, decoration: BoxDecoration(color: YTSTheme.danger, shape: BoxShape.circle)),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(trip.pickupAddress, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 16),
                          Text(trip.dropoffAddress, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 12),
                // Details row
                Row(
                  children: [
                    _tripDetail(Icons.directions_car, trip.rideTypeName),
                    const SizedBox(width: 20),
                    _tripDetail(Icons.straighten, trip.distanceDisplay),
                    const SizedBox(width: 20),
                    _tripDetail(Icons.access_time, trip.timeDisplay),
                    const Spacer(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(trip.fareDisplay, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: YTSTheme.primary)),
                        Text('Fare', style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Driver info
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(10)),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: YTSTheme.primaryLight,
                        child: const Icon(Icons.person, color: Colors.white, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(trip.driverName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                            Text(trip.vehiclePlate, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star, color: YTSTheme.accent, size: 16),
                          const SizedBox(width: 2),
                          Text(trip.driverRating.toString(), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tripDetail(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: YTSTheme.textGray),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 12, color: YTSTheme.textGray)),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return 'Today, ${DateFormat('HH:mm').format(date)}';
    }
    if (date.year == now.year && date.month == now.month && date.day == now.day - 1) {
      return 'Yesterday, ${DateFormat('HH:mm').format(date)}';
    }
    return DateFormat('MMM d, yyyy • HH:mm').format(date);
  }

  void _showLogoutDialog(AuthProvider auth) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Logout?'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              auth.logout();
              Navigator.of(ctx).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: YTSTheme.primary),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}