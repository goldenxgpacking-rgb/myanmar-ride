import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';
import 'real_name_verification_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: YTSTheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Profile', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          final user = auth.currentUser;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Profile header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10)],
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 44,
                      backgroundColor: YTSTheme.primary,
                      child: Text(
                        (user?.name.isNotEmpty == true ? user!.name[0] : 'P').toUpperCase(),
                        style: const TextStyle(fontSize: 36, color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(user?.name ?? 'Passenger', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: YTSTheme.textDark)),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.phone, size: 14, color: YTSTheme.textGray),
                        const SizedBox(width: 4),
                        Text('+95 ${user?.phone ?? ''}', style: const TextStyle(fontSize: 14, color: YTSTheme.textGray)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Menu items
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10)],
                ),
                child: Column(
                  children: [
                    _menuTile(context, Icons.person_outline, 'Edit Name', () => _showEditNameDialog(context, auth)),
                    _divider(),
                    _menuTile(context, Icons.verified_user_outlined, 'Real Name Verification', () => _showRealNameVerification(context)),
                    _divider(),
                    _menuTile(context, Icons.notifications_outlined, 'Notifications', () => _showComingSoon(context)),
                    _divider(),
                    _menuTile(context, Icons.language, 'Language', () => _showLanguageDialog(context)),
                    _divider(),
                    _menuTile(context, Icons.dark_mode_outlined, 'Dark Mode', () => _showComingSoon(context)),
                    _divider(),
                    _menuTile(context, Icons.help_outline, 'Help & Support', () => _showComingSoon(context)),
                    _divider(),
                    _menuTile(context, Icons.privacy_tip_outlined, 'Privacy Policy', () => _showComingSoon(context)),
                    _divider(),
                    _menuTile(context, Icons.description_outlined, 'Terms of Service', () => _showComingSoon(context)),
                    _divider(),
                    _menuTile(
                      context, Icons.logout, 'Logout',
                      () => _showLogoutDialog(context, auth),
                      color: YTSTheme.danger,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // SOS card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE53935), Color(0xFFC62828)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: YTSTheme.danger.withValues(alpha: 0.4), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, color: Colors.white, size: 28),
                        SizedBox(width: 10),
                        Text('Emergency SOS', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'In case of emergency, tap the SOS button to share your trip details with your emergency contacts.',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _showSosDialog(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: YTSTheme.danger,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: const Icon(Icons.sos, size: 20),
                        label: const Text('SOS Emergency', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Version
              Center(
                child: Text('YTS v1.0.0', style: TextStyle(fontSize: 12, color: Colors.grey[400])),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _menuTile(BuildContext context, IconData icon, String label, VoidCallback onTap, {Color? color}) {
    return ListTile(
      leading: Icon(icon, color: color ?? YTSTheme.textGray, size: 22),
      title: Text(label, style: TextStyle(fontSize: 15, color: color ?? YTSTheme.textDark, fontWeight: color != null ? FontWeight.w600 : FontWeight.normal)),
      trailing: Icon(Icons.chevron_right, color: Colors.grey[400], size: 20),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    );
  }

  Widget _divider() => Divider(height: 1, indent: 56, endIndent: 16, color: Colors.grey[200]);

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Coming soon!')),
    );
  }

  void _showEditNameDialog(BuildContext context, AuthProvider auth) {
    final controller = TextEditingController(text: auth.currentUser?.name ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Edit Name'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Your name'),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                auth.updateName(controller.text.trim());
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Name updated!')));
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _langTile(ctx, 'English', true),
            _langTile(ctx, 'Myanmar (Burmese)', false),
          ],
        ),
      ),
    );
  }

  Widget _langTile(BuildContext ctx, String lang, bool selected) {
    return ListTile(
      title: Text(lang),
      trailing: selected ? const Icon(Icons.check, color: YTSTheme.primary) : null,
      onTap: () => Navigator.pop(ctx),
    );
  }

  void _showSosDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: YTSTheme.danger, size: 28),
            const SizedBox(width: 8),
            const Text('SOS Alert'),
          ],
        ),
        content: const Text(
          'This will alert your emergency contacts with your current location and trip details.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('SOS alert sent to your emergency contacts!'),
                  backgroundColor: YTSTheme.danger,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: YTSTheme.danger),
            child: const Text('Send SOS'),
          ),
        ],
      ),
    );
  }

  void _showRealNameVerification(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RealNameVerificationScreen()),
    );
  }

  void _showLogoutDialog(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Logout'),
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
            style: ElevatedButton.styleFrom(backgroundColor: YTSTheme.danger),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}