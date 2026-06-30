import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../auth/providers/auth_provider.dart';

enum TransactionType { credit, debit }
enum TransactionStatus { pending, completed, failed }

class WalletTransaction {
  final String id;
  final DateTime date;
  final double amount;
  final TransactionType type;
  final TransactionStatus status;
  final String title;
  final String? fromLocation;
  final String? toLocation;

  const WalletTransaction({
    required this.id,
    required this.date,
    required this.amount,
    required this.type,
    required this.status,
    required this.title,
    this.fromLocation,
    this.toLocation,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'amount': amount,
      'type': type.name,
      'status': status.name,
      'title': title,
      'fromLocation': fromLocation,
      'toLocation': toLocation,
    };
  }

  factory WalletTransaction.fromJson(Map<String, dynamic> json) {
    return WalletTransaction(
      id: json['id'],
      date: DateTime.parse(json['date']),
      amount: json['amount'],
      type: TransactionType.values.firstWhere((e) => e.name == json['type']),
      status: TransactionStatus.values.firstWhere((e) => e.name == json['status']),
      title: json['title'],
      fromLocation: json['fromLocation'],
      toLocation: json['toLocation'],
    );
  }
}

class WalletState {
  final double balance;
  final List<WalletTransaction> transactions;

  const WalletState({
    required this.balance,
    required this.transactions,
  });

  WalletState copyWith({
    double? balance,
    List<WalletTransaction>? transactions,
  }) {
    return WalletState(
      balance: balance ?? this.balance,
      transactions: transactions ?? this.transactions,
    );
  }
}

class WalletNotifier extends Notifier<WalletState> {
  @override
  WalletState build() {
    final authState = ref.watch(authProvider);
    final phone = authState.currentUserPhone;
    if (phone != null) {
      _loadWalletForUser(phone);
    } else {
      return const WalletState(balance: 0.0, transactions: []);
    }
    return const WalletState(balance: 0.0, transactions: []);
  }

  Future<void> _loadWalletForUser(String phone) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final balance = prefs.getDouble('wallet_balance_$phone');
      final jsonString = prefs.getString('wallet_transactions_$phone');
      
      if (jsonString != null && balance != null) {
        final List<dynamic> decoded = jsonDecode(jsonString);
        final loadedHistory = decoded.map((e) => WalletTransaction.fromJson(e)).toList();
        state = WalletState(balance: balance, transactions: loadedHistory);
      } else {
        state = const WalletState(balance: 0.0, transactions: []);
        _saveWalletForUser(phone);
      }
    } catch (e) {
      state = const WalletState(balance: 0.0, transactions: []);
    }
  }

  Future<void> _saveWalletForUser(String phone) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('wallet_balance_$phone', state.balance);
    final jsonList = state.transactions.map((e) => e.toJson()).toList();
    await prefs.setString('wallet_transactions_$phone', jsonEncode(jsonList));
  }

  void addEarnings(double amount, String rideId, String from, String to) {
    final phone = ref.read(authProvider).currentUserPhone;
    final newTransaction = WalletTransaction(
      id: rideId,
      date: DateTime.now(),
      amount: amount,
      type: TransactionType.credit,
      status: TransactionStatus.completed,
      title: 'Trip Earnings',
      fromLocation: from,
      toLocation: to,
    );
    
    var newList = [newTransaction, ...state.transactions];
    if (newList.length > 50) newList = newList.sublist(0, 50); // Keep max 50 wallet txs

    state = state.copyWith(
      balance: state.balance + amount,
      transactions: newList,
    );
    if (phone != null) {
      _saveWalletForUser(phone);
    }
  }

  void requestWithdrawal(double amount) {
    final phone = ref.read(authProvider).currentUserPhone;
    if (amount > state.balance) return;
    
    final newTransaction = WalletTransaction(
      id: 'W-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
      date: DateTime.now(),
      amount: amount,
      type: TransactionType.debit,
      status: TransactionStatus.pending,
      title: 'Withdrawal to Bank',
    );

    var newList = [newTransaction, ...state.transactions];
    if (newList.length > 50) newList = newList.sublist(0, 50);

    state = state.copyWith(
      balance: state.balance - amount,
      transactions: newList,
    );
    if (phone != null) {
      _saveWalletForUser(phone);
    }
  }
}

final walletProvider = NotifierProvider<WalletNotifier, WalletState>(() {
  return WalletNotifier();
});
