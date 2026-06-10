import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/driver_model.dart';
import '../../providers/driver_auth_provider.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';

/// Driver earnings screen - fetches real data from backend
class DriverEarningsScreen extends StatefulWidget {
  const DriverEarningsScreen({super.key});

  @override
  State<DriverEarningsScreen> createState() => _DriverEarningsScreenState();
}

class _DriverEarningsScreenState extends State<DriverEarningsScreen> {
  Map<String, dynamic>? _earnings;
  List<Map<String, dynamic>> _recentRides = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchData());
  }

  Future<void> _fetchData() async {
    final driver = context.read<DriverAuthProvider>().currentDriver;
    if (driver == null) return;

    setState(() => _isLoading = true);

    try {
      // Fetch earnings and recent rides in parallel
      final earningsResult = await ApiService.get('/api/drivers/${driver.id}/earnings');
      final ridesResult = await ApiService.get('/api/drivers/${driver.id}/rides');

      if (mounted) {
        setState(() {
          if (earningsResult['success'] == true) {
            _earnings = earningsResult['earnings'] as Map<String, dynamic>?;
          }
          if (ridesResult['success'] == true) {
            _recentRides = (ridesResult['rides'] as List<dynamic>?)
                ?.map((r) => r as Map<String, dynamic>)
                .toList() ?? [];
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final driver = context.watch<DriverAuthProvider>().currentDriver;
    if (driver == null) return const SizedBox.shrink();

    if (_isLoading) {
      return const Scaffold(
        backgroundColor: YTSTheme.background,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final earn = _earnings ?? {};
    final todayTotal = (earn['today_total'] as num?)?.toDouble() ?? 0;
    final todayTrips = (earn['today_trips'] as num?)?.toInt() ?? 0;
    final todayKm = (earn['today_km'] as num?)?.toDouble() ?? 0;
    final totalTrips = (earn['total_trips'] as num?)?.toInt() ?? 0;
    final totalEarned = (earn['total_earned'] as num?)?.toDouble() ?? 0;
    final avgRating = (earn['avg_rating'] as num?)?.toDouble() ?? 5.0;

    return Scaffold(
      backgroundColor: YTSTheme.background,
      appBar: AppBar(
        title: const Text('Earnings', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: YTSTheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildTodayCard(todayTotal),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: _statCard('Trips Today', '$todayTrips', Icons.drive_eta)),
              const SizedBox(width: 12),
              Expanded(child: _statCard('Distance', '${todayKm.toInt()} km', Icons.straighten)),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _statCard('Total Earned', 'Ks ${totalEarned.toInt()}', Icons.trending_up)),
              const SizedBox(width: 12),
              Expanded(child: _statCard('Rating', '$avgRating ★', Icons.star)),
            ]),
            const SizedBox(height: 16),
            _buildAllTimeCard(totalTrips, totalEarned, avgRating),
            const SizedBox(height: 16),
            _buildRecentTrips(),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayCard(double total) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [YTSTheme.primary, YTSTheme.primaryLight]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text('Today\'s Earning', style: const TextStyle(fontSize: 14, color: Colors.white70)),
          const SizedBox(height: 8),
          Text('Ks ${total.toInt()}', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)],
      ),
      child: Column(children: [
        Icon(icon, size: 22, color: YTSTheme.primary),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[500]), textAlign: TextAlign.center),
      ]),
    );
  }

  Widget _buildAllTimeCard(int totalTrips, double totalEarned, double avgRating) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.blue[800]!, Colors.blue[600]!]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _allTimeItem('Total Trips', '$totalTrips'),
          Container(width: 1, height: 40, color: Colors.white24),
          _allTimeItem('Total Earned', 'Ks ${totalEarned.toInt()}'),
          Container(width: 1, height: 40, color: Colors.white24),
          _allTimeItem('Avg Rating', '$avgRating ★'),
        ],
      ),
    );
  }

  Widget _allTimeItem(String label, String value) {
    return Column(children: [
      Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
      const SizedBox(height: 2),
      Text(label, style: const TextStyle(fontSize: 10, color: Colors.white60)),
    ]);
  }

  Widget _buildRecentTrips() {
    if (_recentRides.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Recent Trips', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text('No trips yet', style: TextStyle(fontSize: 14, color: Colors.grey[400])),
        ]),
      );
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Recent Trips', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ..._recentRides.take(5).map((ride) {
          final pickup = ride['pickup_address']?.toString() ?? '';
          final dest = ride['dest_address']?.toString() ?? '';
          final price = (ride['price'] as num?)?.toDouble() ?? 0;
          final status = ride['status']?.toString() ?? '';
          final color = status == 'completed' ? Colors.green : Colors.orange;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                child: Icon(Icons.directions_car, size: 20, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('$pickup → $dest', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(status.toUpperCase(), style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                ]),
              ),
              Text('Ks ${price.toInt()}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: YTSTheme.primary)),
            ]),
          );
        }),
      ]),
    );
  }
}
