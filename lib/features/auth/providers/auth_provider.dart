import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthState {
  final bool isLoggedIn;
  final bool hasCompletedRegistration;
  final bool isLoading;
  final String? currentUserPhone;
  
  const AuthState({
    this.isLoggedIn = false,
    this.hasCompletedRegistration = false,
    this.isLoading = true,
    this.currentUserPhone,
  });

  AuthState copyWith({
    bool? isLoggedIn,
    bool? hasCompletedRegistration,
    bool? isLoading,
    String? currentUserPhone,
  }) {
    return AuthState(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      hasCompletedRegistration: hasCompletedRegistration ?? this.hasCompletedRegistration,
      isLoading: isLoading ?? this.isLoading,
      currentUserPhone: currentUserPhone ?? this.currentUserPhone,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    _checkAuthStatus();
    return const AuthState(isLoading: true);
  }

  Future<void> _checkAuthStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    final currentUserPhone = prefs.getString('currentUserPhone');
    final hasCompletedRegistration = currentUserPhone != null
        ? (prefs.getBool('hasCompletedRegistration_$currentUserPhone') ?? false)
        : false;
    state = AuthState(
      isLoggedIn: isLoggedIn,
      hasCompletedRegistration: hasCompletedRegistration,
      currentUserPhone: currentUserPhone,
      isLoading: false,
    );
  }

  Future<void> login(String phoneNumber) async {
    // Simulated API Call
    await Future.delayed(const Duration(seconds: 2));
  }

  Future<void> verifyOtp(String phoneNumber, String otp) async {
    // Simulated API Call
    await Future.delayed(const Duration(seconds: 1));
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('currentUserPhone', phoneNumber);
    
    final hasCompletedRegistration = prefs.getBool('hasCompletedRegistration_$phoneNumber') ?? false;
    
    state = AuthState(
      isLoggedIn: true,
      hasCompletedRegistration: hasCompletedRegistration,
      currentUserPhone: phoneNumber,
      isLoading: false,
    );
  }

  Future<void> completeRegistration() async {
    final prefs = await SharedPreferences.getInstance();
    if (state.currentUserPhone != null) {
      await prefs.setBool('hasCompletedRegistration_${state.currentUserPhone}', true);
    }
    state = AuthState(
      isLoggedIn: state.isLoggedIn,
      hasCompletedRegistration: true,
      currentUserPhone: state.currentUserPhone,
      isLoading: false,
    );
  }
  
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('isLoggedIn');
    await prefs.remove('currentUserPhone');
    state = const AuthState(
      isLoggedIn: false,
      hasCompletedRegistration: false,
      currentUserPhone: null,
      isLoading: false,
    );
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(() {
  return AuthNotifier();
});
