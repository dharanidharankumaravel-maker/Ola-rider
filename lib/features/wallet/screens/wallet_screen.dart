import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../providers/wallet_provider.dart';
import '../widgets/withdrawal_sheet.dart';
import '../widgets/bank_details_sheet.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/custom_button.dart';

class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  void _openWithdrawalSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const WithdrawalSheet(),
    );
  }

  void _openBankDetailsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const BankDetailsSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final walletState = ref.watch(walletProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text('Wallet & Earnings', style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.bold, color: textColor)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBalanceCard(context, walletState.balance),
              AppSpacing.gapXL,
              Row(
                children: [
                  Expanded(
                    child: CustomButton.primary(
                      text: 'Withdraw Funds',
                      icon: const Icon(Icons.account_balance_wallet, color: Colors.white, size: 20),
                      onPressed: () => _openWithdrawalSheet(context),
                    ),
                  ),
                  AppSpacing.gapSM,
                  Expanded(
                    child: CustomButton.outline(
                      text: 'Bank Details',
                      icon: const Icon(Icons.account_balance, size: 20),
                      onPressed: () => _openBankDetailsSheet(context),
                    ),
                  ),
                ],
              ),
              AppSpacing.gapXXL,
              Text('Transaction Ledger', style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.bold, color: textColor)),
              AppSpacing.gapMD,
              _buildHistoryList(context, walletState.transactions),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceCard(BuildContext context, double balance) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: isDark ? AppColors.darkGradient : AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLG),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text('Available Balance', style: AppTypography.titleMedium.copyWith(color: Colors.white70)),
          AppSpacing.gapSM,
          Text('₹ ${balance.toStringAsFixed(2)}', style: AppTypography.headlineLarge.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
          AppSpacing.gapMD,
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(AppSpacing.radiusXL),
            ),
            child: Text('Next auto-payout: Monday', style: AppTypography.labelMedium.copyWith(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryList(BuildContext context, List<WalletTransaction> transactions) {
    if (transactions.isEmpty) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final subtitleColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
      
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Text('No transactions yet.', style: AppTypography.bodyLarge.copyWith(color: subtitleColor)),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: transactions.length,
      separatorBuilder: (context, index) => Divider(color: Theme.of(context).brightness == Brightness.dark ? AppColors.dividerDark : AppColors.dividerLight),
      itemBuilder: (context, index) {
        final tx = transactions[index];
        final isCredit = tx.type == TransactionType.credit;
        final isCompleted = tx.status == TransactionStatus.completed;
        final isPending = tx.status == TransactionStatus.pending;

        Color statusColor = AppColors.error;
        if (isCompleted) statusColor = AppColors.success;
        if (isPending) statusColor = AppColors.warning;

        IconData txIcon = isCredit ? Icons.arrow_downward : Icons.arrow_upward;
        Color txIconColor = isCredit ? AppColors.success : AppColors.error;

        final isDark = Theme.of(context).brightness == Brightness.dark;
        final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
        final subtitleColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          leading: CircleAvatar(
            backgroundColor: txIconColor.withValues(alpha: 0.1),
            child: Icon(txIcon, color: txIconColor),
          ),
          title: Text(tx.title, style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold, color: textColor)),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(DateFormat('dd MMM yyyy, hh:mm a').format(tx.date), style: AppTypography.labelMedium.copyWith(color: subtitleColor)),
              if (tx.fromLocation != null && tx.toLocation != null) ...[
                AppSpacing.gapXXS,
                Text(
                  '${tx.fromLocation} → ${tx.toLocation}', 
                  style: AppTypography.labelSmall.copyWith(color: textColor),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isCredit ? '+' : '-'} ₹ ${tx.amount.toStringAsFixed(2)}',
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: isCredit ? AppColors.success : textColor,
                ),
              ),
              Text(
                tx.status.name.toUpperCase(),
                style: AppTypography.labelSmall.copyWith(color: statusColor, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        );
      },
    );
  }
}
