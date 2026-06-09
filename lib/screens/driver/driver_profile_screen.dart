import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/driver_model.dart';
import '../../providers/driver_auth_provider.dart';
import '../../theme/app_theme.dart';

/// Driver profile screen
class DriverProfileScreen extends StatelessWidget {
  const DriverProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<DriverAuthProvider>();
    final driver = auth.currentDriver;
    if (driver == null) return const SizedBox.shrink();

    return Scaffold(
      backgroundColor: YTSTheme.background,
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: YTSTheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Profile header card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)]),
              child: Row(children: [
                CircleAvatar(radius: 36, backgroundColor: YTSTheme.primaryLight.withValues(alpha: 0.2), child: Text(driver.name[0], style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: YTSTheme.primary))),
                const SizedBox(width: 16),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(driver.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  Text('+95 ${driver.phone}', style: TextStyle(fontSize: 13, color: Colors.grey[600])),
                  const SizedBox(height: 4),
                  Row(children: [
                    Icon(Icons.star, size: 16, color: YTSTheme.accent),
                    const SizedBox(width: 2),
                    Text('${driver.ratingDisplay} (${driver.totalTrips} trips)', style: TextStyle(fontSize: 13, color: Colors.grey[700], fontWeight: FontWeight.w500)),
                  ]),
                ])),
                IconButton(onPressed: () {}, icon: const Icon(Icons.edit_outlined, color: Colors.grey)),
              ]),
            ),
            const SizedBox(height: 20),

            // Vehicle info
            _sectionTitle('Vehicle Info'),
            const SizedBox(height: 8),
            _infoTile(Icons.directions_car, 'Vehicle Type', driver.vehicleType),
            _infoTile(Icons.badge, 'Plate Number', driver.vehiclePlate),
            _infoTile(Icons.palette, 'Color', driver.vehicleColor),

            const SizedBox(height: 24),

            // Menu items
            _menuTile(context, Icons.history, 'Trip History', () {}),
            _menuTile(context, Icons.account_balance_wallet, 'Payment & Payouts', () {}),
            _menuTile(context, Icons.verified_user, 'Documents', () {}, trailing: Container(padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(6)), child: Text('Verified', style: TextStyle(fontSize: 11, color: Colors.green[700], fontWeight: FontWeight.w600)))),
            _menuTile(context, Icons.support_agent, 'Help & Support', () {}),
            _menuTile(context, Icons.settings, 'Settings', () {}),
            _menuTile(context, Icons.info_outline, 'About YTS', () {}),

            const SizedBox(height: 12),

            // Logout
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _showLogoutDialog(context, auth),
                icon: const Icon(Icons.logout, color: Colors.red),
                label: const Text('Logout', style: TextStyle(fontSize: 15, color: Colors.red, fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),

            const SizedBox(height: 8),
            Text('Version 1.0.0 (Driver)', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.grey[400])),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: YTSTheme.textGray, letterSpacing: 0.5)),
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        Container(width: 40, height: 40, decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10)), child: Icon(icon, size: 20, color: Colors.grey[600])),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
          Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
        ]),
      ]),
    );
  }

  Widget _menuTile(BuildContext context, IconData icon, String label, VoidCallback onTap, {Widget? trailing}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 2),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: YTSTheme.textGray),
        title: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
        trailing: trailing ?? const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, DriverAuthProvider auth) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout?'),
        content: const Text('Are you sure you want to go offline and logout?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              auth.logout();
              Navigator.of(context).pushReplacementNamed('/driver-login');
            },
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
