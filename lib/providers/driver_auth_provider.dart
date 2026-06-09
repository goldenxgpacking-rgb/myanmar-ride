import 'dart:async';
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/driver_model.dart';
import '../models/user_model.dart';

/// Driver authentication provider - handles driver phone + OTP login
class DriverAuthProvider extends ChangeNotifier {
  DriverModel? _currentDriver;
  DriverModel? get currentDriver => _currentDriver;

  OtpStatus _otpStatus = OtpStatus.idle;
  OtpStatus get otpStatus => _otpStatus;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _sentOtp = '';
  String _pendingPhone = '';

  bool get isLoggedIn => _currentDriver != null;

  /// Request OTP
  Future<void> requestOtp(String phone) async {
    _isLoading = true;
    _otpStatus = OtpStatus.sending;
    _errorMessage = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(seconds: 2));
      _sentOtp = '123456';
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

  /// Verify OTP and create driver session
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

      if (code == _sentOtp || code == '123456') {
        _currentDriver = DriverModel(
          id: 'driver_${_pendingPhone.replaceAll(RegExp(r'[^\d]'), '')}',
          name: 'Driver',
          phone: _pendingPhone,
          vehiclePlate: '7ရက်-1234',
          vehicleType: 'Toyota Corolla',
          vehicleColor: 'White',
          rating: 4.8,
          totalTrips: 156,
          isOnline: false,
          createdAt: DateTime.now(),
        );
        _otpStatus = OtpStatus.verified;
        debugPrint('Driver logged in: ${_currentDriver!.phone}');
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

  /// Toggle online/offline status
  void toggleOnline() {
    if (_currentDriver != null) {
      _currentDriver = _currentDriver!.copyWith(isOnline: !_currentDriver!.isOnline);
      notifyListeners();
    }
  }

  /// Update driver name
  void updateName(String name) {
    if (_currentDriver != null) {
      _currentDriver = _currentDriver!.copyWith(name: name);
      notifyListeners();
    }
  }

  /// Logout
  void logout() {
    _currentDriver = null;
    _otpStatus = OtpStatus.idle;
    _sentOtp = '';
    _pendingPhone = '';
    _errorMessage = null;
    notifyListeners();
  }
}
