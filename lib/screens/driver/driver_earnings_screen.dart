import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/driver_model.dart';
import '../../providers/driver_auth_provider.dart';
import '../../theme/app_theme.dart';

/// Driver earnings screen - shows daily/weekly/monthly income
class DriverEarningsScreen extends StatelessWidget {
  const DriverEarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final driver = context.watch<DriverAuthProvider>().currentDriver;
    if (driver == null) return const SizedBox.shrink();

    return Scaffold(
      backgroundColor: YTSTheme.background,
      appBar: AppBar(
        title: const Text('Earnings'),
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
            // Today's earning card
            _buildTodayCard(),
            const SizedBox(height: 16),

            // Stats row
            Row(children: [
              Expanded(child: _statCard('Trips Today', '8', Icons.drive_eta)),
              const SizedBox(width: 12),
              Expanded(child: _statCard('Hours Online', '6.5', Icons.access_time)),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _statCard('Avg per Trip', 'Ks 3,200', Icons.trending_up)),
              const SizedBox(width: 12),
              Expanded(child: _statCard('Rating', '${driver.ratingDisplay} ★', Icons.star)),
            ]),
            const SizedBox(height: 20),

            // Weekly summary
            _buildWeeklySummary(),
            const SizedBox(height: 20),

            // Recent trips
            _buildRecentTrips(),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [YTSTheme.primary, YTSTheme.primaryLight]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text('Today\'s Earning', style: TextStyle(fontSize: 14, color: Colors.white70)),
          const SizedBox(height: 8),
          const Text('Ks 25,600', style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 4),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.arrow_upward, size: 16, color: Colors.greenAccent[200]),
            Text(' +12% vs yesterday', style: TextStyle(fontSize: 13, color: Colors.greenAccent[200])),
          ]),
        ],
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)]),
      child: Column(children: [
        Icon(icon, size: 22, color: YTSTheme.primary),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[500]), textAlign: TextAlign.center),
      ]),
    );
  }

  Widget _buildWeeklySummary() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('This Week', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text('Ks 156,800 total · 48 trips', style: TextStyle(fontSize: 13, color: Colors.grey[600])),
        const SizedBox(height: 16),

        // Simple bar chart
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _barDay('Mon', 0.6),
            _barDay('Tue', 0.75),
            _barDay('Wed', 0.45),
            _barDay('Thu', 0.9),
            _barDay('Fri', 1.0),
            _barDay('Sat', 0.85),
            _barDay('Sun', 0.55, isToday: true),
          ],
        ),
      ],
    ),
    );
  }

  Widget _barDay(String day, double heightRatio, {bool isToday = false}) {
    return Column(children: [
      Container(
        width: 28,
        height: 80 * heightRatio,
        decoration: BoxDecoration(
          color: isToday ? YTSTheme.primary : YTSTheme.primary.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(6),
        ),
      ),
      const SizedBox(height: 4),
      Text(day, style: TextStyle(fontSize: 11, fontWeight: isToday ? FontWeight.bold : FontWeight.normal, color: isToday ? YTSTheme.primary : Colors.grey[600])),
    ]);
  }

  Widget _buildRecentTrips() {
    final trips = [
      {'time': '10:30 AM', 'route': 'Bogyoke → Airport', 'fare': 'Ks 4,500'},
      {'time': '09:15 AM', 'route': 'Inya Lake → Downtown', 'fare': 'Ks 2,800'},
      {'time': '08:00 AM', 'route': 'Hlaing → Tarmwe', 'fare': 'Ks 3,200'},
      {'time': 'Yesterday', 'route': 'North Dagon → Sanchaung', 'fare': 'Ks 5,100'},
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Recent Trips', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ...trips.map((t) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(children: [
            Container(width: 40, height: 40, decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10)), child: Icon(Icons.directions_car, size: 20, color: Colors.grey[600])),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t['route'] as String, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
              Text(t['time'] as String, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
            ])),
            Text(t['fare'] as String, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: YTSTheme.primary)),
          ]),
        )),
      ],
    ));
  }
}
