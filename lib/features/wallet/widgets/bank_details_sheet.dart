import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../profile/providers/profile_provider.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../shared/widgets/custom_button.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';

class BankDetailsSheet extends ConsumerStatefulWidget {
  const BankDetailsSheet({super.key});

  @override
  ConsumerState<BankDetailsSheet> createState() => _BankDetailsSheetState();
}

class _BankDetailsSheetState extends ConsumerState<BankDetailsSheet> {
  bool _isEditing = false;
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _bankNameController;
  late TextEditingController _accountNumberController;
  late TextEditingController _ifscController;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileProvider);
    _bankNameController = TextEditingController(text: profile.bankName ?? '');
    _accountNumberController = TextEditingController(text: profile.bankAccountNumber ?? '');
    _ifscController = TextEditingController(text: profile.ifscCode ?? '');
  }

  @override
  void dispose() {
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _ifscController.dispose();
    super.dispose();
  }

  void _saveBankDetails() {
    if (_formKey.currentState!.validate()) {
      final profile = ref.read(profileProvider);
      final updatedProfile = profile.copyWith(
        bankName: _bankNameController.text.trim(),
        bankAccountNumber: _accountNumberController.text.trim(),
        ifscCode: _ifscController.text.trim(),
      );
      ref.read(profileProvider.notifier).updateProfile(updatedProfile);
      setState(() {
        _isEditing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bank details updated successfully!'), backgroundColor: AppColors.success),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final dividerColor = isDark ? AppColors.dividerDark : AppColors.dividerLight;

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: AppSpacing.xl,
        right: AppSpacing.xl,
        top: AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusXL)),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: dividerColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              AppSpacing.gapXL,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _isEditing ? 'Edit Bank Details' : 'Bank Details',
                    style: AppTypography.headlineSmall.copyWith(fontWeight: FontWeight.bold, color: textColor),
                  ),
                  if (!_isEditing)
                    IconButton(
                      icon: const Icon(Icons.edit, color: AppColors.primary),
                      onPressed: () => setState(() => _isEditing = true),
                    ),
                ],
              ),
              AppSpacing.gapXL,
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    CustomTextField(
                      label: 'Bank Name', 
                      controller: _bankNameController, 
                      prefixIcon: Icons.account_balance,
                      enabled: _isEditing,
                    ),
                    AppSpacing.gapMD,
                    CustomTextField(
                      label: 'Account Number', 
                      controller: _accountNumberController, 
                      prefixIcon: Icons.numbers, 
                      isObscure: !_isEditing,
                      enabled: _isEditing,
                    ),
                    AppSpacing.gapMD,
                    CustomTextField(
                      label: 'IFSC Code', 
                      controller: _ifscController, 
                      prefixIcon: Icons.code,
                      enabled: _isEditing,
                    ),
                    AppSpacing.gapMD,
                    if (_isEditing)
                      Row(
                        children: [
                          Expanded(
                            child: CustomButton.outline(
                              text: 'Cancel',
                              onPressed: () => setState(() {
                                final profile = ref.read(profileProvider);
                                _bankNameController.text = profile.bankName ?? '';
                                _accountNumberController.text = profile.bankAccountNumber ?? '';
                                _ifscController.text = profile.ifscCode ?? '';
                                _isEditing = false;
                              }),
                            ),
                          ),
                          AppSpacing.gapMD,
                          Expanded(
                            child: CustomButton.primary(
                              text: 'Save',
                              onPressed: _saveBankDetails,
                            ),
                          ),
                        ],
                      )
                    else
                      CustomButton.secondary(
                        text: 'Close',
                        onPressed: () => Navigator.pop(context),
                      ),
                    AppSpacing.gapXL,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
