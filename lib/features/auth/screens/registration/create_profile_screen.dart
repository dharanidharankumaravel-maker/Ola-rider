import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../profile/providers/profile_provider.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_app_bar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';

class CreateProfileScreen extends ConsumerStatefulWidget {
  const CreateProfileScreen({super.key});

  @override
  ConsumerState<CreateProfileScreen> createState() => _CreateProfileScreenState();
}

class _CreateProfileScreenState extends ConsumerState<CreateProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  
  File? _profileImage;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
    }
  }

  void _showImageSourceDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLG)),
      ),
      builder: (BuildContext context) {
        final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library, color: AppColors.primary),
                title: Text('Photo Library', style: AppTypography.titleMedium.copyWith(color: textColor)),
                onTap: () {
                  _pickImage(ImageSource.gallery);
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera, color: AppColors.primary),
                title: Text('Camera', style: AppTypography.titleMedium.copyWith(color: textColor)),
                onTap: () {
                  _pickImage(ImageSource.camera);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final profile = ref.read(profileProvider);
      ref.read(profileProvider.notifier).updateProfile(
        profile.copyWith(
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          profileImagePath: _profileImage?.path,
        ),
      );
      context.push('/register/bank');
    }
  }

  Widget _buildPhoneField(bool isDark, Color textColor, Color bgColor, Color borderColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          const Text('🇮🇳', style: TextStyle(fontSize: 20)),
          AppSpacing.gapSM,
          Text(
            '+91',
            style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.bold, color: textColor),
          ),
          AppSpacing.gapMD,
          Expanded(
            child: Consumer(
              builder: (context, ref, child) {
                final profile = ref.watch(profileProvider);
                return Text(
                  profile.phoneNumber,
                  style: AppTypography.bodyLarge.copyWith(
                    fontWeight: FontWeight.bold,
                    color: textColor,
                    letterSpacing: 1.5,
                  ),
                );
              },
            ),
          ),
          const Icon(Icons.verified, color: AppColors.success, size: 20),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final cardColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final inputBg = isDark ? AppColors.inputBackgroundDark : AppColors.inputBackgroundLight;
    final borderColor = isDark ? AppColors.dividerDark : AppColors.dividerLight;
    final hintColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: const CustomAppBar(title: 'Create Profile'),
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
                      Center(
                        child: Stack(
                          children: [
                            CircleAvatar(
                              radius: 54,
                              backgroundColor: inputBg,
                              backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
                              child: _profileImage == null
                                  ? Icon(Icons.person, size: 54, color: hintColor)
                                  : null,
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: _showImageSourceDialog,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      AppSpacing.gapXL,
                      CustomTextField(
                        hintText: 'First Name', 
                        controller: _firstNameController, 
                        validator: (val) => val == null || val.isEmpty ? 'Please enter first name' : null
                      ),
                      AppSpacing.gapMD,
                      CustomTextField(
                        hintText: 'Last Name', 
                        controller: _lastNameController, 
                        validator: (val) => val == null || val.isEmpty ? 'Please enter last name' : null
                      ),
                      AppSpacing.gapMD,
                      CustomTextField(
                        hintText: 'Home Address', 
                        controller: _addressController, 
                        validator: (val) => val == null || val.isEmpty ? 'Please enter home address' : null
                      ),
                      AppSpacing.gapMD,
                      CustomTextField(
                        hintText: 'Password', 
                        controller: _passwordController, 
                        isPassword: true, 
                        validator: (val) => val == null || val.length < 6 ? 'Password must be at least 6 characters' : null
                      ),
                      AppSpacing.gapMD,
                      _buildPhoneField(isDark, textColor, inputBg, borderColor),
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
                  text: 'REGISTER',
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
