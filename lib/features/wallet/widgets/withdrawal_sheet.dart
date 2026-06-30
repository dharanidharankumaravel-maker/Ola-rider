import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/wallet_provider.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../shared/widgets/custom_button.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';

class WithdrawalSheet extends ConsumerStatefulWidget {
  const WithdrawalSheet({super.key});

  @override
  ConsumerState<WithdrawalSheet> createState() => _WithdrawalSheetState();
}

class _WithdrawalSheetState extends ConsumerState<WithdrawalSheet> {
  final TextEditingController _amountController = TextEditingController();
  final List<double> _quickAmounts = [500, 1000, 2000];

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _handleWithdraw() {
    final walletState = ref.read(walletProvider);
    final amountText = _amountController.text;
    if (amountText.isEmpty) {
      _showSnackBar('Please enter an amount', isError: true);
      return;
    }

    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      _showSnackBar('Please enter a valid amount', isError: true);
      return;
    }

    if (amount < 500) {
      _showSnackBar('Minimum withdrawal amount is ₹ 500', isError: true);
      return;
    }

    if (amount > walletState.balance) {
      _showSnackBar('Insufficient balance', isError: true);
      return;
    }

    // Capture the ScaffoldMessengerState before the widget tree context is popped
    final messenger = ScaffoldMessenger.of(context);

    // Process withdrawal
    ref.read(walletProvider.notifier).requestWithdrawal(amount);
    context.pop();
    
    messenger.showSnackBar(
      SnackBar(
        content: Text('Withdrawal of ₹ $amount initiated successfully!'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _showSnackBar(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final walletState = ref.watch(walletProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final bgColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtitleColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final boxBgColor = isDark ? AppColors.skeletonDark : AppColors.inputBackgroundLight;
    final borderColor = isDark ? AppColors.dividerDark : AppColors.dividerLight;

    return Container(
      padding: EdgeInsets.only(
        left: AppSpacing.xl,
        right: AppSpacing.xl,
        top: AppSpacing.xl,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusXL)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Withdraw Funds', style: AppTypography.headlineSmall.copyWith(fontWeight: FontWeight.bold, color: textColor)),
              IconButton(icon: Icon(Icons.close, color: textColor), onPressed: () => context.pop()),
            ],
          ),
          AppSpacing.gapMD,
          Text('Available Balance: ₹ ${walletState.balance}', style: AppTypography.bodyMedium.copyWith(color: subtitleColor)),
          AppSpacing.gapMD,
          CustomTextField(
            label: 'Amount to withdraw',
            controller: _amountController,
            keyboardType: TextInputType.number,
            prefixIcon: Icons.currency_rupee,
          ),
          AppSpacing.gapMD,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ..._quickAmounts.map((amount) => _buildQuickAmountChip(amount, textColor, borderColor)),
              _buildMaxChip(walletState.balance),
            ],
          ),
          AppSpacing.gapXL,
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: boxBgColor,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
            ),
            child: Row(
              children: [
                Icon(Icons.account_balance, color: subtitleColor),
                AppSpacing.gapMD,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Bank Account', style: AppTypography.labelMedium.copyWith(color: subtitleColor)),
                    Text('HDFC Bank ending in 1234', style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold, color: textColor)),
                  ],
                ),
              ],
            ),
          ),
          AppSpacing.gapXXL,
          CustomButton.primary(
            text: 'Confirm Withdrawal',
            onPressed: _handleWithdraw,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAmountChip(double amount, Color textColor, Color borderColor) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _amountController.text = amount.toInt().toString();
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          border: Border.all(color: borderColor),
          borderRadius: BorderRadius.circular(AppSpacing.radiusXL),
        ),
        child: Text('₹${amount.toInt()}', style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.bold, color: textColor)),
      ),
    );
  }

  Widget _buildMaxChip(double balance) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _amountController.text = balance.toInt().toString();
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          border: Border.all(color: AppColors.primary),
          borderRadius: BorderRadius.circular(AppSpacing.radiusXL),
        ),
        child: Text('Max', style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.bold, color: AppColors.primary)),
      ),
    );
  }
}
