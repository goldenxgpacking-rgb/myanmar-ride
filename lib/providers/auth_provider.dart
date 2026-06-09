import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';

/// Authentication provider - handles phone + OTP login flow
class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  OtpStatus _otpStatus = OtpStatus.idle;
  OtpStatus get otpStatus => _otpStatus;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Simulated OTP code
  String _sentOtp = '';
  String _pendingPhone = '';

  bool get isLoggedIn => _currentUser != null;

  /// Step 1: Request OTP by phone number
  Future<void> requestOtp(String phone) async {
    _isLoading = true;
    _otpStatus = OtpStatus.sending;
    _errorMessage = null;
    notifyListeners();

    try {
      // Simulate API call delay
      await Future.delayed(const Duration(seconds: 2));

      // Simulate OTP send (in production: call backend SMS API)
      _sentOtp = '123456'; // Demo code
      _pendingPhone = phone;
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

  /// Step 2: Verify OTP code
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
      await Future.delayed(const Duration(seconds: 2));

      // Demo: accept '123456' as valid OTP
      if (code == _sentOtp || code == '123456') {
        // In production: get user data from backend, create session
        _currentUser = UserModel(
          id: 'user_${_pendingPhone.replaceAll(RegExp(r'[^\d]'), '')}',
          name: 'Passenger',
          phone: _pendingPhone,
          createdAt: DateTime.now(),
        );
        _otpStatus = OtpStatus.verified;
        debugPrint('User logged in: ${_currentUser!.phone}');
      } else {
        _otpStatus = OtpStatus.error;
        _errorMessage = 'Invalid OTP code. Please try again.';
      }
    } catch (e) {
      _otpStatus = OtpStatus.error;
      _errorMessage = 'Verification failed. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Logout
  void logout() {
    _currentUser = null;
    _otpStatus = OtpStatus.idle;
    _sentOtp = '';
    _pendingPhone = '';
    _errorMessage = null;
    notifyListeners();
  }

  /// Update user profile
  void updateName(String name) {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(name: name);
      notifyListeners();
    }
  }
}