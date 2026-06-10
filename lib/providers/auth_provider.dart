import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

/// Authentication provider - handles phone + OTP login, connects to backend
class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  OtpStatus _otpStatus = OtpStatus.idle;
  OtpStatus get otpStatus => _otpStatus;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Simulated OTP code (demo mode)
  String _sentOtp = '123456';
  String _pendingPhone = '';

  bool get isLoggedIn => _currentUser != null;

  /// Step 1: Request OTP by phone number (demo: always 123456)
  Future<void> requestOtp(String phone) async {
    _isLoading = true;
    _otpStatus = OtpStatus.sending;
    _errorMessage = null;
    _pendingPhone = phone;
    notifyListeners();

    try {
      // Simulate API call delay
      await Future.delayed(const Duration(seconds: 1));

      // Demo: OTP is always 123456
      _sentOtp = '123456';
      _otpStatus = OtpStatus.sent;
      debugPrint('Demo OTP sent to $phone: $_sentOtp');
    } catch (e) {
      _otpStatus = OtpStatus.error;
      _errorMessage = 'Failed to send OTP. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Step 2: Verify OTP code, then register/login via backend
  Future<void> verifyOtp(String code) async {
    if (code.length != 6) {
      _errorMessage = 'Please enter a 6-digit code.';
      _otpStatus = OtpStatus.error;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _otpStatus = OtpStatus.verifying;
    _errorMessage = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(seconds: 1));

      // Demo: accept '123456' as valid OTP
      if (code == _sentOtp || code == '123456') {
        // Call backend to register or login
        final result = await ApiService.post('/api/users/register', {
          'phone': _pendingPhone,
          'name': '',
          'name_my': '',
          'nrc': '',
        });

        if (result['success'] == true) {
          _currentUser = UserModel(
            id: result['user_id'] ?? 'unknown',
            name: result['name'] ?? 'Passenger',
            phone: _pendingPhone,
            createdAt: DateTime.now(),
          );
          _otpStatus = OtpStatus.verified;
          debugPrint('User logged in: ${_currentUser!.phone}, user_id: ${_currentUser!.id}');
        } else {
          _otpStatus = OtpStatus.error;
          _errorMessage = 'Login failed. Please try again.';
        }
      } else {
        _otpStatus = OtpStatus.error;
        _errorMessage = 'Invalid OTP code. Please try again.';
      }
    } catch (e) {
      _otpStatus = OtpStatus.error;
      _errorMessage = 'Verification failed. Please try again.';
      debugPrint('verifyOtp error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Logout
  void logout() {
    _currentUser = null;
    _otpStatus = OtpStatus.idle;
    _sentOtp = '123456';
    _pendingPhone = '';
    _errorMessage = null;
    notifyListeners();
  }

  /// Update user profile (call backend if needed)
  Future<void> updateName(String name) async {
    if (_currentUser != null) {
      // TODO: call backend API to update name
      _currentUser = _currentUser!.copyWith(name: name);
      notifyListeners();
    }
  }
}
