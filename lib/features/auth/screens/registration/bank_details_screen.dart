import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../profile/providers/profile_provider.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_app_bar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';

class BankDetailsScreen extends ConsumerStatefulWidget {
  const BankDetailsScreen({super.key});

  @override
  ConsumerState<BankDetailsScreen> createState() => _BankDetailsScreenState();
}

class _BankDetailsScreenState extends ConsumerState<BankDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _bankNameController = TextEditingController();
  final TextEditingController _accountHolderController = TextEditingController();
  final TextEditingController _accountNumberController = TextEditingController();
  final TextEditingController _swiftController = TextEditingController();

  @override
  void dispose() {
    _bankNameController.dispose();
    _accountHolderController.dispose();
    _accountNumberController.dispose();
    _swiftController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final profile = ref.read(profileProvider);
      ref.read(profileProvider.notifier).updateProfile(
        profile.copyWith(
          bankName: _bankNameController.text.trim(),
          bankAccountNumber: _accountNumberController.text.trim(),
          ifscCode: _swiftController.text.trim(),
        ),
      );
      context.push('/register/personal_doc');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final cardColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final hintColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: const CustomAppBar(title: 'Bank Details'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLG),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      CustomTextField(
                        hintText: 'Bank Name', 
                        controller: _bankNameController, 
                        validator: (val) => val == null || val.isEmpty ? 'Required' : null
                      ),
                      AppSpacing.gapMD,
                      CustomTextField(
                        hintText: 'Account Holder Name', 
                        controller: _accountHolderController, 
                        validator: (val) => val == null || val.isEmpty ? 'Required' : null
                      ),
                      AppSpacing.gapMD,
                      CustomTextField(
                        hintText: 'Account Number', 
                        controller: _accountNumberController, 
                        keyboardType: TextInputType.number,
                        validator: (val) => val == null || val.isEmpty ? 'Required' : null
                      ),
                      AppSpacing.gapMD,
                      CustomTextField(
                        hintText: 'Swift / IFSC Code', 
                        controller: _swiftController, 
                        validator: (val) => val == null || val.isEmpty ? 'Required' : null
                      ),
                    ],
                  ),
                ),
                AppSpacing.gapXXL,
                Center(
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: AppTypography.bodySmall.copyWith(
                        color: hintColor,
                        height: 1.5,
                      ),
                      children: [
                        const TextSpan(text: 'By continuing, I confirm that I have read & agree to the\n'),
                        TextSpan(
                          text: 'Terms & conditions',
                          style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.bold, color: textColor),
                        ),
                        const TextSpan(text: ' and '),
                        TextSpan(
                          text: 'Privacy policy',
                          style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.bold, color: textColor),
                        ),
                      ],
                    ),
                  ),
                ),
                AppSpacing.gapXL,
                CustomButton.primary(
                  text: 'NEXT',
                  onPressed: _submitForm,
                ),
                AppSpacing.gapXL,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
