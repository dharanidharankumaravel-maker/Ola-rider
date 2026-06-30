import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile_model.dart';
import '../../auth/providers/auth_provider.dart';

class ProfileNotifier extends Notifier<UserProfile> {
  @override
  UserProfile build() {
    final authState = ref.watch(authProvider);
    final phone = authState.currentUserPhone;
    
    final defaultProfile = UserProfile(
      firstName: 'Rajesh',
      lastName: 'Kumar',
      phoneNumber: phone ?? '9876543210',
      email: 'rajesh@example.com',
      profileImagePath: null, 
      vehicleModel: 'Maruti Suzuki Dzire',
      vehicleNumber: 'MH 12 AB 1234',
      dlExpiryDate: DateTime.now().add(const Duration(days: 300)),
      insuranceExpiryDate: DateTime.now().subtract(const Duration(days: 5)),
      isApprovedByAdmin: true,
      bankName: 'HDFC Bank',
      bankAccountNumber: 'XXXXXX1234',
      ifscCode: 'HDFC0001234',
    );

    if (phone != null) {
      _loadProfileForUser(phone, defaultProfile);
    }
    
    return defaultProfile;
  }

  Future<void> _loadProfileForUser(String phone, UserProfile defaultProfile) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('user_profile_$phone');
    if (jsonString != null) {
      try {
        final decoded = jsonDecode(jsonString);
        state = UserProfile.fromJson(decoded);
      } catch (e) {
        // Fallback
      }
    } else {
      // For a fresh user, initialize a blank profile
      state = UserProfile(
        firstName: '',
        lastName: '',
        phoneNumber: phone,
        email: '',
        profileImagePath: null,
        vehicleModel: '',
        vehicleNumber: '',
        dlExpiryDate: DateTime.now().add(const Duration(days: 300)),
        insuranceExpiryDate: DateTime.now().add(const Duration(days: 300)),
        isApprovedByAdmin: false,
        bankName: '',
        bankAccountNumber: '',
        ifscCode: '',
      );
    }
  }

  Future<void> _saveProfileForUser(String phone, UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_profile_$phone', jsonEncode(profile.toJson()));
  }

  void updateProfile(UserProfile newProfile) {
    final phone = ref.read(authProvider).currentUserPhone;
    state = newProfile;
    if (phone != null) {
      _saveProfileForUser(phone, newProfile);
    }
  }
}

final profileProvider = NotifierProvider<ProfileNotifier, UserProfile>(() {
  return ProfileNotifier();
});
