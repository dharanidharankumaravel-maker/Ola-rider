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

class AddVehicleScreen extends ConsumerStatefulWidget {
  const AddVehicleScreen({super.key});

  @override
  ConsumerState<AddVehicleScreen> createState() => _AddVehicleScreenState();
}

class _AddVehicleScreenState extends ConsumerState<AddVehicleScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _serviceTypeController = TextEditingController();
  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _modelController = TextEditingController();
  final TextEditingController _manufacturerController = TextEditingController();
  final TextEditingController _numberPlateController = TextEditingController();
  final TextEditingController _colorController = TextEditingController();

  @override
  void dispose() {
    _serviceTypeController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _manufacturerController.dispose();
    _numberPlateController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final profile = ref.read(profileProvider);
      ref.read(profileProvider.notifier).updateProfile(
        profile.copyWith(
          vehicleModel: '${_brandController.text.trim()} ${_modelController.text.trim()}',
          vehicleNumber: _numberPlateController.text.trim().toUpperCase(),
        ),
      );
      context.push('/register/vehicle_doc');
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
      appBar: const CustomAppBar(title: 'Add Vehicle'),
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
                        hintText: 'Service Type (e.g. Sedan, SUV, Auto)', 
                        controller: _serviceTypeController, 
                        validator: (val) => val == null || val.isEmpty ? 'Required' : null
                      ),
                      AppSpacing.gapMD,
                      CustomTextField(
                        hintText: 'Brand (e.g. Maruti Suzuki, Hyundai)', 
                        controller: _brandController, 
                        validator: (val) => val == null || val.isEmpty ? 'Required' : null
                      ),
                      AppSpacing.gapMD,
                      CustomTextField(
                        hintText: 'Model (e.g. Dzire, i20)', 
                        controller: _modelController, 
                        validator: (val) => val == null || val.isEmpty ? 'Required' : null
                      ),
                      AppSpacing.gapMD,
                      CustomTextField(
                        hintText: 'Manufacturer Year', 
                        controller: _manufacturerController, 
                        validator: (val) => val == null || val.isEmpty ? 'Required' : null
                      ),
                      AppSpacing.gapMD,
                      CustomTextField(
                        hintText: 'Number Plate (e.g. MH 12 AB 1234)', 
                        controller: _numberPlateController, 
                        validator: (val) => val == null || val.isEmpty ? 'Required' : null
                      ),
                      AppSpacing.gapMD,
                      CustomTextField(
                        hintText: 'Color', 
                        controller: _colorController, 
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
                  text: 'REGISTER VEHICLE',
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
