import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/theme_provider.dart';
import '../providers/settings_provider.dart';
import '../../auth/providers/auth_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  void _showLogoutConfirmation(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Logout', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          content: Text('Are you sure you want to log out?', style: GoogleFonts.inter()),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: GoogleFonts.inter(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context); // Close dialog
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) {
                  context.go('/login');
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text('Logout', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _showLanguageDialog(BuildContext context, WidgetRef ref, String currentLang) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Select Language', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('English'),
                trailing: currentLang == 'English' ? const Icon(Icons.check, color: Colors.blue) : null,
                onTap: () {
                  ref.read(settingsProvider.notifier).setLanguage('English');
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Tamil'),
                trailing: currentLang == 'Tamil' ? const Icon(Icons.check, color: Colors.blue) : null,
                onTap: () {
                  ref.read(settingsProvider.notifier).setLanguage('Tamil');
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Hindi'),
                trailing: currentLang == 'Hindi' ? const Icon(Icons.check, color: Colors.blue) : null,
                onTap: () {
                  ref.read(settingsProvider.notifier).setLanguage('Hindi');
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Removed _showPlaceholderSnackbar

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Settings', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          _buildSectionHeader('Appearance'),
          _buildRadioListTile(context, 'Light Mode', themeMode == ThemeMode.light, () {
            ref.read(themeProvider.notifier).setThemeMode(ThemeMode.light);
          }),
          _buildRadioListTile(context, 'Dark Mode', themeMode == ThemeMode.dark, () {
            ref.read(themeProvider.notifier).setThemeMode(ThemeMode.dark);
          }),
          _buildRadioListTile(context, 'System Default', themeMode == ThemeMode.system, () {
            ref.read(themeProvider.notifier).setThemeMode(ThemeMode.system);
          }),

          _buildSectionHeader('About App'),
          _buildExpandableSection(
            context, 
            Icons.info_outline, 
            'About App', 
            'Trego Driver App v1.0.0\n\nTrego is a modern ride-hailing platform designed to provide the best experience for our driver partners. Drive with Trego and maximize your earnings with transparency and ease.'
          ),

          _buildSectionHeader('Legal'),
          _buildExpandableSection(
            context,
            Icons.gavel_outlined,
            'Terms & Conditions',
            'By using the Trego platform, you agree to our standard terms of service. You must maintain a valid driver\'s license, ensure your vehicle is registered and insured, and comply with all local transportation laws.'
          ),
          _buildExpandableSection(
            context,
            Icons.privacy_tip_outlined,
            'Privacy Policy',
            'We value your privacy. Trego collects location data, device information, and profile details to match you with riders and process payments. We do not sell your personal data to third parties.'
          ),

          _buildSectionHeader('Preferences'),
          SwitchListTile(
            secondary: Icon(Icons.notifications_active_outlined, color: Theme.of(context).primaryColor),
            title: Text('Notification Settings', style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
            value: settings.notificationsEnabled,
            onChanged: (val) => ref.read(settingsProvider.notifier).toggleNotifications(val),
            activeThumbColor: Theme.of(context).primaryColor,
          ),
          _buildListTile(
            context, 
            Icons.language_outlined, 
            'Language Selection', 
            trailingText: settings.language, 
            onTap: () => _showLanguageDialog(context, ref, settings.language)
          ),

          _buildSectionHeader('Support'),
          _buildExpandableSection(
            context,
            Icons.help_outline,
            'Help & Support',
            'Need help with a ride or facing app issues?\nVisit our Help Center in the app or read through our comprehensive FAQs to troubleshoot common problems.'
          ),
          _buildExpandableSection(
            context,
            Icons.contact_support_outlined,
            'Contact Us',
            'Email: driver-support@trego.com\nPhone: +91 98765 43210\nHours: 24/7 Available for emergency support.'
          ),

          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: ElevatedButton.icon(
              onPressed: () => _showLogoutConfirmation(context, ref),
              icon: const Icon(Icons.logout),
              label: Text('Logout', style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.withValues(alpha: 0.1),
                foregroundColor: Colors.red,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade600,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildListTile(BuildContext context, IconData icon, String title, {String? trailingText, VoidCallback? onTap}) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).primaryColor),
      title: Text(title, style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
      trailing: trailingText != null 
          ? Text(trailingText, style: GoogleFonts.inter(color: Colors.grey.shade600))
          : const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }

  Widget _buildRadioListTile(BuildContext context, String title, bool isSelected, VoidCallback onTap) {
    return ListTile(
      title: Text(title, style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
      trailing: isSelected 
          ? Icon(Icons.radio_button_checked, color: Theme.of(context).primaryColor)
          : const Icon(Icons.radio_button_unchecked, color: Colors.grey),
      onTap: onTap,
    );
  }

  Widget _buildExpandableSection(BuildContext context, IconData icon, String title, String content) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        leading: Icon(icon, color: Theme.of(context).primaryColor),
        title: Text(title, style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1A1A24) : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.05)),
              ),
              child: Text(
                content,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  height: 1.5,
                  color: isDark ? const Color(0xFFFFFFFF).withValues(alpha: 0.5) : const Color(0xFF000000).withValues(alpha: 0.5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
