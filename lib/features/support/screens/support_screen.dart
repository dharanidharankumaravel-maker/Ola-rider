import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_app_bar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _subjectController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submitIssue() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    // Simulate API submission
    await Future.delayed(const Duration(milliseconds: 1500));

    if (mounted) {
      setState(() {
        _isSubmitting = false;
      });

      _showSuccessDialog();
      _subjectController.clear();
      _descriptionController.clear();
    }
  }

  void _showSuccessDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dialogBg = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtitleColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    showDialog(
      context: context,
      builder: (context) {
        return Center(
          child: Material(
            type: MaterialType.transparency,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.8,
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: dialogBg,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLG),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle, color: AppColors.success, size: 64),
                  AppSpacing.gapLG,
                  Text(
                    'Ticket Submitted',
                    style: AppTypography.titleLarge.copyWith(color: textColor, fontWeight: FontWeight.bold),
                  ),
                  AppSpacing.gapSM,
                  Text(
                    'Our support team will review your report and contact you shortly.',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyMedium.copyWith(color: subtitleColor, height: 1.5),
                  ),
                  AppSpacing.gapXL,
                  CustomButton.primary(
                    text: 'CLOSE',
                    onPressed: () => context.pop(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _initiateCall() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Mock call initiated to: +91 1800 123 456'),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _initiateEmail() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Mock email client opened to: support@alorides.com'),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final cardColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtitleColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final dividerColor = isDark ? AppColors.dividerDark : AppColors.dividerLight;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: const CustomAppBar(title: 'Help & Support'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. FAQs Header
              Text('Frequently Asked Questions', style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.bold, color: textColor)),
              AppSpacing.gapMD,
              _buildFaqSection(cardColor, textColor, subtitleColor, dividerColor),
              AppSpacing.gapXL,

              // 2. Contact Support
              Text('Contact Support', style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.bold, color: textColor)),
              AppSpacing.gapMD,
              Row(
                children: [
                  Expanded(
                    child: _buildContactCard(
                      context,
                      icon: Icons.phone_in_talk,
                      title: 'Call Us',
                      subtitle: '24/7 Driver Helpline',
                      onTap: _initiateCall,
                      cardColor: cardColor,
                      textColor: textColor,
                      subtitleColor: subtitleColor,
                    ),
                  ),
                  AppSpacing.gapMD,
                  Expanded(
                    child: _buildContactCard(
                      context,
                      icon: Icons.email,
                      title: 'Email Us',
                      subtitle: 'Average response: 2h',
                      onTap: _initiateEmail,
                      cardColor: cardColor,
                      textColor: textColor,
                      subtitleColor: subtitleColor,
                    ),
                  ),
                ],
              ),
              AppSpacing.gapXL,

              // 3. Report an Issue Form
              Text('Report an Issue', style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.bold, color: textColor)),
              AppSpacing.gapMD,
              _buildReportForm(cardColor, textColor, subtitleColor),
              AppSpacing.gapXL,

              // 4. About Us
              _buildAboutSection(cardColor, textColor, subtitleColor),
              AppSpacing.gapXXL,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFaqSection(Color cardColor, Color textColor, Color subtitleColor, Color dividerColor) {
    final faqs = [
      {
        'q': 'How do I withdraw my earnings?',
        'a': 'You can request bank withdrawals directly from the Wallet Ledger tab. Go to Wallet, tap "Withdraw Funds", enter the amount, and confirm. Payouts take 1-2 business days.'
      },
      {
        'q': 'What do I do if a passenger cancels a trip?',
        'a': 'If a passenger cancels a trip after you have already arrived at the pickup location, a standard cancellation fee is automatically credited to your wallet balance.'
      },
      {
        'q': 'How are my driver ratings calculated?',
        'a': 'Your rating is calculated as the average of the star ratings given to you by passengers for your last 100 completed trips.'
      },
    ];

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLG),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLG),
        child: ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: faqs.length,
          separatorBuilder: (context, index) => Divider(height: 1, color: dividerColor),
          itemBuilder: (context, index) {
            final faq = faqs[index];
            return Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                title: Text(faq['q']!, style: AppTypography.titleMedium.copyWith(color: textColor, fontWeight: FontWeight.bold)),
                iconColor: AppColors.primary,
                collapsedIconColor: textColor.withValues(alpha: 0.6),
                childrenPadding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
                children: [
                  Text(faq['a']!, style: AppTypography.bodyMedium.copyWith(color: subtitleColor, height: 1.5)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildContactCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required Color cardColor,
    required Color textColor,
    required Color subtitleColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLG),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              child: Icon(icon, color: AppColors.primary, size: 24),
            ),
            AppSpacing.gapMD,
            Text(title, style: AppTypography.titleMedium.copyWith(color: textColor, fontWeight: FontWeight.bold)),
            AppSpacing.gapXXS,
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall.copyWith(color: subtitleColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportForm(Color cardColor, Color textColor, Color subtitleColor) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLG),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            CustomTextField(
              hintText: 'Issue Subject',
              controller: _subjectController,
              validator: (val) => val == null || val.isEmpty ? 'Please enter a subject' : null,
            ),
            AppSpacing.gapMD,
            CustomTextField(
              hintText: 'Describe the issue...',
              controller: _descriptionController,
              maxLines: 4,
              validator: (val) => val == null || val.isEmpty ? 'Please describe the problem' : null,
            ),
            AppSpacing.gapXL,
            CustomButton.primary(
              text: 'SUBMIT REPORT',
              onPressed: _submitIssue,
              isLoading: _isSubmitting,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutSection(Color cardColor, Color textColor, Color subtitleColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLG),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          Image.asset('assets/images/alo_logo.png', width: 64, height: 64, fit: BoxFit.contain),
          AppSpacing.gapMD,
          Text('ALO Driver App', style: AppTypography.titleMedium.copyWith(color: textColor, fontWeight: FontWeight.bold)),
          AppSpacing.gapXXS,
          Text('Version 1.0.0 (Build 1)', style: AppTypography.bodySmall.copyWith(color: subtitleColor)),
          AppSpacing.gapMD,
          Text(
            '© 2026 ALO Mobility Inc. All rights reserved. Registered driver application for ride-hailing services.',
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(color: subtitleColor, height: 1.4),
          ),
        ],
      ),
    );
  }
}
