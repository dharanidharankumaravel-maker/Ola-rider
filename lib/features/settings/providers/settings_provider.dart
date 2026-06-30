import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  final bool notificationsEnabled;
  final String language;

  const AppSettings({
    required this.notificationsEnabled,
    required this.language,
  });

  AppSettings copyWith({
    bool? notificationsEnabled,
    String? language,
  }) {
    return AppSettings(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      language: language ?? this.language,
    );
  }
}

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    _loadSettings();
    return const AppSettings(notificationsEnabled: true, language: 'English');
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final notifs = prefs.getBool('notifications_enabled') ?? true;
    final lang = prefs.getString('language') ?? 'English';
    state = AppSettings(notificationsEnabled: notifs, language: lang);
  }

  void toggleNotifications(bool value) async {
    state = state.copyWith(notificationsEnabled: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', value);
  }

  void setLanguage(String lang) async {
    state = state.copyWith(language: lang);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', lang);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(() {
  return SettingsNotifier();
});
