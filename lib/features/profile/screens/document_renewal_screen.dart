import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../profile/providers/profile_provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/custom_button.dart';

class DocumentRenewalScreen extends ConsumerStatefulWidget {
  final String documentType;

  const DocumentRenewalScreen({super.key, required this.documentType});

  @override
  ConsumerState<DocumentRenewalScreen> createState() => _DocumentRenewalScreenState();
}

class _DocumentRenewalScreenState extends ConsumerState<DocumentRenewalScreen> {
  int _uploadStateFront = 2;
  int _uploadStateBack = 2;
  XFile? _fileFront;
  XFile? _fileBack;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(bool isFront) async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      
      if (image != null) {
        setState(() {
          if (isFront) {
            _uploadStateFront = 1;
          } else {
            _uploadStateBack = 1;
          }
        });

        await Future.delayed(const Duration(seconds: 1));

        if (mounted) {
          setState(() {
            if (isFront) {
              _uploadStateFront = 0;
              _fileFront = image;
            } else {
              _uploadStateBack = 0;
              _fileBack = image;
            }
          });
        }
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  void _submitDocument() {
    if (_uploadStateFront == 0 && _uploadStateBack == 0) {
      final profile = ref.read(profileProvider);
      
      if (widget.documentType == 'Driving License') {
        ref.read(profileProvider.notifier).updateProfile(
          profile.copyWith(dlExpiryDate: DateTime.now().add(const Duration(days: 365)))
        );
      } else if (widget.documentType == 'Insurance') {
        ref.read(profileProvider.notifier).updateProfile(
          profile.copyWith(insuranceExpiryDate: DateTime.now().add(const Duration(days: 365)))
        );
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Document successfully renewed!')),
      );
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload both front and back sides.')),
      );
    }
  }

  Widget _buildUploadBox(String label, int state, XFile? file, VoidCallback onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final boxBorder = state == 0 ? AppColors.success : (isDark ? AppColors.dividerDark : AppColors.dividerLight);
    final boxBg = isDark ? AppColors.skeletonDark : AppColors.inputBackgroundLight;
    final textColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          border: Border.all(color: boxBorder),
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
                        : Container(color: boxBg, child: const Center(child: Icon(Icons.check_circle, color: AppColors.success))),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.cloud_upload_outlined, color: textColor, size: 32),
                      AppSpacing.gapSM,
                      Text(label, style: AppTypography.labelLarge.copyWith(color: textColor)),
                    ],
                  ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtitleColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(
          'Renew ${widget.documentType}',
          style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.bold, color: textColor),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Upload New Document',
                style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.bold, color: textColor),
              ),
              AppSpacing.gapSM,
              Text(
                'Please upload clear photos of both sides of your new ${widget.documentType}.',
                style: AppTypography.bodyMedium.copyWith(color: subtitleColor),
              ),
              AppSpacing.gapXXL,
              Row(
                children: [
                  Expanded(child: _buildUploadBox("Front Side", _uploadStateFront, _fileFront, () => _pickImage(true))),
                  AppSpacing.gapMD,
                  Expanded(child: _buildUploadBox("Back Side", _uploadStateBack, _fileBack, () => _pickImage(false))),
                ],
              ),
              const Spacer(),
              CustomButton.primary(
                text: 'SUBMIT FOR APPROVAL',
                onPressed: _submitDocument,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
