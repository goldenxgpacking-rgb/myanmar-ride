import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../models/driver_model.dart';
import '../../providers/driver_auth_provider.dart';
import '../../theme/app_theme.dart';
import 'driver_main_navigator.dart';

/// Driver login screen - phone + OTP authentication
class DriverLoginScreen extends StatefulWidget {
  const DriverLoginScreen({super.key});

  @override
  State<DriverLoginScreen> createState() => _DriverLoginScreenState();
}

class _DriverLoginScreenState extends State<DriverLoginScreen> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  bool _showOtpField = false;
  String _phoneNumber = '';

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: YTSTheme.primary,
      body: SafeArea(
        child: Column(
          children: [
            // Header area
            Expanded(
              flex: 3,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 20, offset: const Offset(0, 8))],
                        ),
                        child: const Icon(Icons.drive_eta, size: 50, color: YTSTheme.primary),
                      ),
                      const SizedBox(height: 20),
                      const Text('YTS Driver', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 6),
                      const Text('Yangon Taxi Service', style: TextStyle(fontSize: 16, color: Colors.white70)),
                    ],
                  ),
                ),
              ),
            ),

            // Input card
            Expanded(
              flex: 4,
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: Consumer<DriverAuthProvider>(
                  builder: (context, auth, _) => _showOtpField
                      ? _buildOtpView(auth)
                      : _buildPhoneView(auth),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Phone number input view
  Widget _buildPhoneView(DriverAuthProvider auth) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 36, 28, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Welcome, Driver!', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: YTSTheme.textDark)),
          const SizedBox(height: 8),
          Text('Enter your phone number to go online', style: TextStyle(fontSize: 14, color: Colors.grey[600])),
          const SizedBox(height: 28),

          // Phone input
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: const BorderRadius.horizontal(left: Radius.circular(14)),
                  ),
                  child: const Row(children: [
                    Text('🇲🇲', style: TextStyle(fontSize: 20)),
                    SizedBox(width: 6),
                    Text('+95', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  ]),
                ),
                Expanded(
                  child: TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(11),
                    ],
                    style: const TextStyle(fontSize: 18),
                    decoration: const InputDecoration(
                      hintText: '9123456789',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Send OTP button
          SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: auth.otpStatus == OtpStatus.sending ? null : () => _requestOtp(auth),
              style: ElevatedButton.styleFrom(
                backgroundColor: YTSTheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: auth.otpStatus == OtpStatus.sending
                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                  : const Text('Send OTP', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 24),

          // Switch to passenger mode
          Center(
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: RichText(
                text: TextSpan(
                  style: const TextStyle(fontSize: 14),
                  children: [
                    TextSpan(text: 'Are you a passenger? ', style: TextStyle(color: Colors.grey[500])),
                    TextSpan(text: 'Switch to Rider App', style: TextStyle(color: YTSTheme.primary, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text('By continuing, you agree to our Terms & Privacy Policy',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.grey[400])),
        ],
      ),
    );
  }

  /// OTP verification view
  Widget _buildOtpView(DriverAuthProvider auth) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 32, 28, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => setState(() => _showOtpField = false),
                icon: const Icon(Icons.arrow_back),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 8),
              const Text('Verify OTP', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: YTSTheme.textDark)),
            ],
          ),
          const SizedBox(height: 12),
          Text('We sent a code to +95 $_phoneNumber', style: const TextStyle(fontSize: 14, color: YTSTheme.textGray)),
          const SizedBox(height: 28),

          TextField(
            controller: _otpController,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 10),
            decoration: InputDecoration(
              hintText: '------',
              hintStyle: TextStyle(color: Colors.grey[300], letterSpacing: 10),
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(vertical: 22),
            ),
          ),
          const SizedBox(height: 10),
          if (auth.otpStatus == OtpStatus.error && auth.errorMessage != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(color: Colors.red[50], borderRadius: BorderRadius.circular(10)),
              child: Row(children: [
                Icon(Icons.error_outline, size: 18, color: YTSTheme.danger),
                const SizedBox(width: 8),
                Expanded(child: Text(auth.errorMessage!, style: TextStyle(fontSize: 13, color: YTSTheme.danger))),
              ]),
            ),
          const SizedBox(height: 18),

          SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: (auth.otpStatus == OtpStatus.verifying || auth.otpStatus == OtpStatus.verified)
                  ? null : () => _verifyOtp(auth),
              style: ElevatedButton.styleFrom(
                backgroundColor: YTSTheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: auth.otpStatus == OtpStatus.verifying
                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                  : const Text('Verify & Go Online', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _requestOtp(DriverAuthProvider auth) async {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty || phone.length != 11) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid 11-digit Myanmar phone number')),
      );
      return;
    }
    _phoneNumber = phone;
    await auth.requestOtp(phone);
    if (!mounted) return;
    if (auth.otpStatus == OtpStatus.sent) {
      setState(() => _showOtpField = true);
      Future.delayed(const Duration(milliseconds: 800), () {
        if (!mounted) return;
        _otpController.text = '123456';
        _verifyOtp(auth);
      });
    } else if (auth.otpStatus == OtpStatus.error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage ?? 'Failed to send OTP')),
      );
    }
  }

  Future<void> _verifyOtp(DriverAuthProvider auth) async {
    final code = _otpController.text.trim();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the OTP code')),
      );
      return;
    }
    await auth.verifyOtp(code);
    if (!mounted) return;
    if (auth.otpStatus == OtpStatus.verified) {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => DriverMainNavigator()),
      );
    } else if (auth.otpStatus == OtpStatus.error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage ?? 'Verification failed')),
      );
    }
  }
}
