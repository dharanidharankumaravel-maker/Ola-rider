import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../providers/auth_provider.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_app_bar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';

class VehicleDocumentScreen extends ConsumerStatefulWidget {
  const VehicleDocumentScreen({super.key});

  @override
  ConsumerState<VehicleDocumentScreen> createState() => _VehicleDocumentScreenState();
}

class _VehicleDocumentScreenState extends ConsumerState<VehicleDocumentScreen> {
  int _rcBookStateFront = 2; // 2 = Not uploaded, 1 = Uploading, 0 = Uploaded
  int _rcBookStateBack = 2;
  XFile? _rcBookFront;
  XFile? _rcBookBack;

  int _insuranceStateFront = 2;
  int _insuranceStateBack = 2;
  XFile? _insuranceFront;
  XFile? _insuranceBack;

  int _ownerCertStateFront = 2;
  int _ownerCertStateBack = 2;
  XFile? _ownerCertFront;
  XFile? _ownerCertBack;

  int _pucStateFront = 2;
  int _pucStateBack = 2;
  XFile? _pucFront;
  XFile? _pucBack;

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImageAndUpload(int docId, bool isFront) async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      
      if (image != null) {
        setState(() {
          if (docId == 0) {
            if (isFront) { _rcBookStateFront = 1; } else { _rcBookStateBack = 1; }
          } else if (docId == 1) {
            if (isFront) { _insuranceStateFront = 1; } else { _insuranceStateBack = 1; }
          } else if (docId == 2) {
            if (isFront) { _ownerCertStateFront = 1; } else { _ownerCertStateBack = 1; }
          } else if (docId == 3) {
            if (isFront) { _pucStateFront = 1; } else { _pucStateBack = 1; }
          }
        });

        await Future.delayed(const Duration(seconds: 1));

        if (mounted) {
          setState(() {
            if (docId == 0) {
              if (isFront) { _rcBookStateFront = 0; _rcBookFront = image; }
              else { _rcBookStateBack = 0; _rcBookBack = image; }
            } else if (docId == 1) {
              if (isFront) { _insuranceStateFront = 0; _insuranceFront = image; }
              else { _insuranceStateBack = 0; _insuranceBack = image; }
            } else if (docId == 2) {
              if (isFront) { _ownerCertStateFront = 0; _ownerCertFront = image; }
              else { _ownerCertStateBack = 0; _ownerCertBack = image; }
            } else if (docId == 3) {
              if (isFront) { _pucStateFront = 0; _pucFront = image; }
              else { _pucStateBack = 0; _pucBack = image; }
            }
          });
        }
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  bool get _isAllUploaded {
    return _rcBookStateFront == 0 &&
           _rcBookStateBack == 0 &&
           _insuranceStateFront == 0 &&
           _insuranceStateBack == 0 &&
           _ownerCertStateFront == 0 &&
           _ownerCertStateBack == 0 &&
           _pucStateFront == 0 &&
           _pucStateBack == 0;
  }

  void _showThankYouDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dialogBg = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtitleColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Center(
          child: Material(
            type: MaterialType.transparency,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.85,
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: dialogBg,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLG),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 20,
                    spreadRadius: 5,
                  )
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      image: const DecorationImage(
                        image: AssetImage('assets/images/alo_logo.png'),
                        fit: BoxFit.contain,
                      ),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 10,
                          spreadRadius: 2,
                        )
                      ],
                    ),
                  ),
                  AppSpacing.gapXL,
                  Text(
                    'Thank you',
                    style: AppTypography.headlineSmall.copyWith(color: textColor, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  AppSpacing.gapMD,
                  Text(
                    'Thank you for registering with ALO Driver. Please complete your registration and wait for account activation.',
                    style: AppTypography.bodyMedium.copyWith(color: subtitleColor, height: 1.6),
                    textAlign: TextAlign.center,
                  ),
                  AppSpacing.gapXXL,
                  CustomButton.primary(
                    text: 'OKAY',
                    onPressed: () async {
                      await ref.read(authProvider.notifier).completeRegistration();
                      if (context.mounted) {
                        Navigator.pop(context);
                        context.go('/home');
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showInfoPopup(String title) {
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
              width: MediaQuery.of(context).size.width * 0.85,
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: dialogBg,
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
                    "Please upload both sides of your valid $title. Make sure that all text, serial numbers, and expiry dates are clearly visible.",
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

    return Scaffold(
      backgroundColor: bgColor,
      appBar: const CustomAppBar(title: 'Vehicle Documents'),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    _buildDocItem(
                      'RC Book', 
                      'Vehicle Registration Smart Card copy', 
                      _rcBookStateFront, 
                      _rcBookStateBack,
                      _rcBookFront,
                      _rcBookBack,
                      () => _pickImageAndUpload(0, true),
                      () => _pickImageAndUpload(0, false),
                      textColor,
                      subtitleColor,
                      cardColor,
                    ),
                    _buildDocItem(
                      'Insurance Policy', 
                      'Third party or Comprehensive policy copy', 
                      _insuranceStateFront, 
                      _insuranceStateBack,
                      _insuranceFront,
                      _insuranceBack,
                      () => _pickImageAndUpload(1, true),
                      () => _pickImageAndUpload(1, false),
                      textColor,
                      subtitleColor,
                      cardColor,
                    ),
                    _buildDocItem(
                      'Owner Certificate', 
                      'Owner ownership confirmation document', 
                      _ownerCertStateFront, 
                      _ownerCertStateBack,
                      _ownerCertFront,
                      _ownerCertBack,
                      () => _pickImageAndUpload(2, true),
                      () => _pickImageAndUpload(2, false),
                      textColor,
                      subtitleColor,
                      cardColor,
                    ),
                    _buildDocItem(
                      'PUC', 
                      'Pollution Under Control certificate copy', 
                      _pucStateFront, 
                      _pucStateBack,
                      _pucFront,
                      _pucBack,
                      () => _pickImageAndUpload(3, true),
                      () => _pickImageAndUpload(3, false),
                      textColor,
                      subtitleColor,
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
                    ? _showThankYouDialog 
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
