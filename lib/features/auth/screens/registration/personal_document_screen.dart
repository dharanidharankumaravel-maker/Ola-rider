import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_app_bar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';

class PersonalDocumentScreen extends StatefulWidget {
  const PersonalDocumentScreen({super.key});

  @override
  State<PersonalDocumentScreen> createState() => _PersonalDocumentScreenState();
}

class _PersonalDocumentScreenState extends State<PersonalDocumentScreen> {
  int _birthCertStateFront = 2; // 2 = Not uploaded, 1 = Uploading, 0 = Uploaded
  int _birthCertStateBack = 2; 
  XFile? _birthCertFront;
  XFile? _birthCertBack;

  int _drivingLicenceStateFront = 2;
  int _drivingLicenceStateBack = 2;
  XFile? _drivingLicenceFront;
  XFile? _drivingLicenceBack;

  int _passportStateFront = 2;
  int _passportStateBack = 2;
  XFile? _passportFront;
  XFile? _passportBack;

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImageAndUpload(int docId, bool isFront) async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      
      if (image != null) {
        setState(() {
          if (docId == 0) {
            if (isFront) { _birthCertStateFront = 1; } else { _birthCertStateBack = 1; }
          } else if (docId == 1) {
            if (isFront) { _drivingLicenceStateFront = 1; } else { _drivingLicenceStateBack = 1; }
          } else if (docId == 2) {
            if (isFront) { _passportStateFront = 1; } else { _passportStateBack = 1; }
          }
        });

        await Future.delayed(const Duration(seconds: 1));

        if (mounted) {
          setState(() {
            if (docId == 0) {
              if (isFront) { _birthCertStateFront = 0; _birthCertFront = image; }
              else { _birthCertStateBack = 0; _birthCertBack = image; }
            } else if (docId == 1) {
              if (isFront) { _drivingLicenceStateFront = 0; _drivingLicenceFront = image; }
              else { _drivingLicenceStateBack = 0; _drivingLicenceBack = image; }
            } else if (docId == 2) {
              if (isFront) { _passportStateFront = 0; _passportFront = image; }
              else { _passportStateBack = 0; _passportBack = image; }
            }
          });
        }
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  bool get _isAllUploaded {
    return _birthCertStateFront == 0 &&
           _birthCertStateBack == 0 &&
           _drivingLicenceStateFront == 0 &&
           _drivingLicenceStateBack == 0 &&
           _passportStateFront == 0 &&
           _passportStateBack == 0;
  }

  void _showInfoPopup(String title) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final popColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtitleColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    showDialog(
      context: context,
      builder: (context) {
        return Center(
          child: Material(
            type: MaterialType.transparency,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.85,
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: popColor,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLG),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.headlineSmall.copyWith(color: textColor, fontWeight: FontWeight.bold),
                  ),
                  AppSpacing.gapMD,
                  Text(
                    "Please upload a clear, legible picture of both sides of your $title. Make sure all texts and details are visible to expedite verification.",
                    style: AppTypography.bodyMedium.copyWith(color: subtitleColor, height: 1.6),
                  ),
                  AppSpacing.gapXL,
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => context.pop(),
                      child: Text(
                        'OKAY',
                        style: AppTypography.titleMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDocItem(
    String title, 
    String subtitle, 
    int stateFront, 
    int stateBack,
    XFile? fileFront,
    XFile? fileBack,
    VoidCallback onTapFront,
    VoidCallback onTapBack,
    Color textColor,
    Color subtitleColor,
    Color dividerColor,
    Color cardColor,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(title, style: AppTypography.titleMedium.copyWith(color: textColor, fontWeight: FontWeight.bold)),
              AppSpacing.gapSM,
              GestureDetector(
                onTap: () => _showInfoPopup(title),
                child: const Icon(Icons.info_outline, color: AppColors.primary, size: 18),
              ),
            ],
          ),
          AppSpacing.gapXS,
          Text(subtitle, style: AppTypography.bodySmall.copyWith(color: subtitleColor), maxLines: 1, overflow: TextOverflow.ellipsis),
          AppSpacing.gapMD,
          Row(
            children: [
              Expanded(child: _buildUploadBox("Front Side", stateFront, fileFront, onTapFront)),
              const SizedBox(width: 16),
              Expanded(child: _buildUploadBox("Back Side", stateBack, fileBack, onTapBack)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUploadBox(String label, int state, XFile? file, VoidCallback onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final boxBg = isDark ? AppColors.inputBackgroundDark : AppColors.inputBackgroundLight;
    final borderCol = state == 0 ? AppColors.success : (isDark ? AppColors.dividerDark : AppColors.dividerLight);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 110,
        decoration: BoxDecoration(
          border: Border.all(color: borderCol, width: state == 0 ? 1.5 : 1.0),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
          color: boxBg,
        ),
        child: state == 1
            ? const Center(child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary))
            : file != null || state == 0
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMD - 1),
                    child: file != null
                        ? Image.file(File(file.path), fit: BoxFit.cover)
                        : Container(color: AppColors.success.withValues(alpha: 0.1), child: const Center(child: Icon(Icons.check_circle, color: AppColors.success, size: 28))),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.cloud_upload_outlined, color: Theme.of(context).brightness == Brightness.dark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                      AppSpacing.gapSM,
                      Text(label, style: AppTypography.labelMedium.copyWith(color: Theme.of(context).brightness == Brightness.dark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
                    ],
                  ),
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
      appBar: const CustomAppBar(title: 'Personal Documents'),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    _buildDocItem(
                      'Birth Certificate', 
                      'Upload your birth certificate for age verification', 
                      _birthCertStateFront,
                      _birthCertStateBack,
                      _birthCertFront,
                      _birthCertBack,
                      () => _pickImageAndUpload(0, true),
                      () => _pickImageAndUpload(0, false),
                      textColor,
                      subtitleColor,
                      dividerColor,
                      cardColor,
                    ),
                    _buildDocItem(
                      'Driving Licence', 
                      'Upload a valid driving licence copy', 
                      _drivingLicenceStateFront,
                      _drivingLicenceStateBack,
                      _drivingLicenceFront,
                      _drivingLicenceBack,
                      () => _pickImageAndUpload(1, true),
                      () => _pickImageAndUpload(1, false),
                      textColor,
                      subtitleColor,
                      dividerColor,
                      cardColor,
                    ),
                    _buildDocItem(
                      'Passport', 
                      'Upload front and back bio pages', 
                      _passportStateFront,
                      _passportStateBack,
                      _passportFront,
                      _passportBack,
                      () => _pickImageAndUpload(2, true),
                      () => _pickImageAndUpload(2, false),
                      textColor,
                      subtitleColor,
                      dividerColor,
                      cardColor,
                    ),
                  ],
                ),
              ),
              AppSpacing.gapLG,
              Center(
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: AppTypography.bodySmall.copyWith(
                      color: subtitleColor,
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
                onPressed: _isAllUploaded 
                    ? () => context.push('/register/vehicle') 
                    : null, // Disabled state
              ),
              AppSpacing.gapXL,
            ],
          ),
        ),
      ),
    );
  }
}
