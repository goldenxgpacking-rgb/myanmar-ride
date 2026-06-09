import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/user_model.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  bool _showOtpField = false;
  String _phoneNumber = '';

  @override
  void initState() {
    super.initState();
    _otpController.addListener(_onOtpChanged);
  }

  void _onOtpChanged() {
    if (_otpController.text.length == 6 && _showOtpField) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      _verifyOtp(auth);
    }
  }

  void _autoFillOtp() {
    if (!_showOtpField || _otpController.text.isNotEmpty) return;
    _otpController.text = '123456';
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      final auth = Provider.of<AuthProvider>(context, listen: false);
      _verifyOtp(auth);
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.removeListener(_onOtpChanged);
    _otpController.dispose();
    super.dispose();
  }

  void _autoVerifyIfNeeded() {
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      if (_showOtpField && _otpController.text.isEmpty) {
        _otpController.text = '123456';
        final auth = Provider.of<AuthProvider>(context, listen: false);
        _verifyOtp(auth);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: YTSTheme.primary,
      body: SafeArea(
        child: Consumer<AuthProvider>(
          builder: (context, auth, _) {
            return Column(
              children: [
                const Spacer(),
                // Logo
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.local_taxi, size: 56, color: YTSTheme.primary),
                ),
                const SizedBox(height: 20),
                const Text('YTS', style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
                const Text('Yangon Taxi Service', style: TextStyle(color: Colors.white70, fontSize: 16)),
                const SizedBox(height: 48),
                // Card
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                    ),
                    child: _showOtpField ? _buildOtpView(auth) : _buildPhoneView(auth),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildPhoneView(AuthProvider auth) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Welcome!', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: YTSTheme.textDark)),
          const SizedBox(height: 8),
          const Text('Enter your phone number to continue', style: TextStyle(fontSize: 14, color: YTSTheme.textGray)),
          const Spacer(),
          // Phone input
          Container(
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey[300]!),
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
          // Forgot Password
          Center(
            child: GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()),
              ),
              child: Text('Forgot Password?', 
                  style: TextStyle(fontSize: 14, color: YTSTheme.primary, fontWeight: FontWeight.w600)),
            ),
          ),
          const SizedBox(height: 8),
          Text('By continuing, you agree to our Terms & Privacy Policy',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
          const SizedBox(height: 0),
        ],
      ),
    );
  }

  Widget _buildOtpView(AuthProvider auth) {
    // SingleChildScrollView ensures button is ALWAYS reachable by scrolling
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 32, 28, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Back + Title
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

          // OTP input — larger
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
          const SizedBox(height: 12),

          // Error message
          if (auth.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(auth.errorMessage!, style: const TextStyle(color: YTSTheme.danger, fontSize: 13), textAlign: TextAlign.center),
            ),

          // Demo hint
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: YTSTheme.accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: YTSTheme.accent.withValues(alpha: 0.3)),
            ),
            child: const Text('Demo: use code 123456', style: TextStyle(fontSize: 13, color: YTSTheme.textGray), textAlign: TextAlign.center),
          ),
          const SizedBox(height: 28),

          // ✅ Verify button — 60pt tall, always reachable via scroll
          SizedBox(
            height: 60,
            child: ElevatedButton(
              onPressed: auth.otpStatus == OtpStatus.verifying ? null : () => _verifyOtp(auth),
              style: ElevatedButton.styleFrom(
                backgroundColor: YTSTheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: auth.otpStatus == OtpStatus.verifying
                  ? const SizedBox(width: 28, height: 28, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                  : const Text('Verify OTP', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 20),

          // Resend
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Didn't get it? ", style: TextStyle(color: Colors.grey[500], fontSize: 14)),
              GestureDetector(
                onTap: () => _requestOtp(auth),
                child: Text('Resend', style: TextStyle(color: YTSTheme.primary, fontWeight: FontWeight.w600, fontSize: 14)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _requestOtp(AuthProvider auth) async {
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
      // 自动填充OTP并验证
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

  Future<void> _verifyOtp(AuthProvider auth) async {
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
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else if (auth.otpStatus == OtpStatus.error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage ?? 'Verification failed')),
      );
    }
  }
}