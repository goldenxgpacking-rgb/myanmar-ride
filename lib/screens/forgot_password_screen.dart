import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/user_model.dart';
import '../theme/app_theme.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  bool _showOtpField = false;
  bool _showPasswordField = false;
  String _phoneNumber = '';
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: YTSTheme.primary,
      appBar: AppBar(
        backgroundColor: YTSTheme.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Forgot Password', style: TextStyle(color: Colors.white)),
      ),
      body: SafeArea(
        child: Consumer<AuthProvider>(
          builder: (context, auth, _) {
            return Column(
              children: [
                const SizedBox(height: 20),
                const Icon(Icons.lock_reset, size: 64, color: Colors.white70),
                const SizedBox(height: 20),
                // Card
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                    ),
                    child: _buildContent(auth),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(AuthProvider auth) {
    if (_showPasswordField) {
      return _buildResetPasswordView(auth);
    } else if (_showOtpField) {
      return _buildOtpView(auth);
    } else {
      return _buildPhoneView(auth);
    }
  }

  Widget _buildPhoneView(AuthProvider auth) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Reset Password', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: YTSTheme.textDark)),
          const SizedBox(height: 8),
          const Text('Enter your phone number to reset password', style: TextStyle(fontSize: 14, color: YTSTheme.textGray)),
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
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildOtpView(AuthProvider auth) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 32, 28, 32),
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
          const SizedBox(height: 12),

          if (auth.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(auth.errorMessage!, style: const TextStyle(color: YTSTheme.danger, fontSize: 13), textAlign: TextAlign.center),
            ),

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
                  : const Text('Verify', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 20),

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

  Widget _buildResetPasswordView(AuthProvider auth) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 32, 28, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => setState(() => _showPasswordField = false),
                icon: const Icon(Icons.arrow_back),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 8),
              const Text('New Password', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: YTSTheme.textDark)),
            ],
          ),
          const SizedBox(height: 12),
          const Text('Set a new password for your account', style: TextStyle(fontSize: 14, color: YTSTheme.textGray)),
          const SizedBox(height: 28),

          // New Password
          Container(
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                hintText: 'New Password',
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                suffixIcon: IconButton(
                  icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Confirm Password
          Container(
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: TextField(
              controller: _confirmPasswordController,
              obscureText: _obscureConfirmPassword,
              decoration: InputDecoration(
                hintText: 'Confirm Password',
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                suffixIcon: IconButton(
                  icon: Icon(_obscureConfirmPassword ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
                  onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),

          SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: () => _resetPassword(auth),
              style: ElevatedButton.styleFrom(
                backgroundColor: YTSTheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('Reset Password', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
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
      setState(() => _showPasswordField = true);
    } else if (auth.otpStatus == OtpStatus.error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage ?? 'Verification failed')),
      );
    }
  }

  Future<void> _resetPassword(AuthProvider auth) async {
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (password.isEmpty || password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password must be at least 6 characters')),
      );
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match')),
      );
      return;
    }

    // TODO: Call API to reset password
    // For demo, just show success
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Password reset successfully!'), backgroundColor: Colors.green),
    );
    
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      Navigator.pop(context);
    });
  }
}
