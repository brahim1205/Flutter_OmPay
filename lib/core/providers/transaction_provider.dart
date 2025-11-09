import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/transaction.dart';
import '../services/api_service.dart';

final transactionProvider = StateNotifierProvider<TransactionNotifier, TransactionState>((ref) {
  return TransactionNotifier();
});

class TransactionState {
  final List<Transaction> transactions;
  final bool isLoading;
  final String? error;
  final bool hasMore;
  final int currentPage;

  TransactionState({
    this.transactions = const [],
    this.isLoading = false,
    this.error,
    this.hasMore = true,
    this.currentPage = 1,
  });

  TransactionState copyWith({
    List<Transaction>? transactions,
    bool? isLoading,
    String? error,
    bool? hasMore,
    int? currentPage,
  }) {
    return TransactionState(
      transactions: transactions ?? this.transactions,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
    );
  }
}

class TransactionNotifier extends StateNotifier<TransactionState> {
  TransactionNotifier() : super(TransactionState()) {
    loadTransactions();
  }

  Future<void> loadTransactions({bool refresh = false}) async {
    if (state.isLoading) return;

    state = state.copyWith(
      isLoading: true,
      error: null,
      currentPage: refresh ? 1 : state.currentPage,
    );

    try {
      // TODO: Implement actual API call
      final response = await ApiService().get('/transactions', queryParameters: {
        'page': state.currentPage,
        'limit': 20,
      });

      // Mock data for now
      final mockTransactions = [
        Transaction(
          id: '1',
          userId: 'user1',
          type: TransactionType.transfer,
          amount: 50000,
          description: 'Transfert vers Mamadou Diallo',
          recipientPhone: '+221771234567',
          recipientName: 'Mamadou Diallo',
          status: TransactionStatus.completed,
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        ),
        Transaction(
          id: '2',
          userId: 'user1',
          type: TransactionType.payment,
          amount: 25000,
          description: 'Paiement électricité SENELEC',
          status: TransactionStatus.completed,
          createdAt: DateTime.now().subtract(const Duration(hours: 4)),
        ),
        Transaction(
          id: '3',
          userId: 'user1',
          type: TransactionType.recharge,
          amount: 10000,
          description: 'Recharge Orange Money',
          status: TransactionStatus.completed,
          createdAt: DateTime.now().subtract(const Duration(hours: 6)),
        ),
      ];

      if (refresh) {
        state = state.copyWith(
          transactions: mockTransactions,
          isLoading: false,
          hasMore: mockTransactions.length >= 20,
          currentPage: 1,
        );
      } else {
        state = state.copyWith(
          transactions: [...state.transactions, ...mockTransactions],
          isLoading: false,
          hasMore: mockTransactions.length >= 20,
          currentPage: state.currentPage + 1,
        );
      }
    } catch (e) {
      state = state.copyWith(
        error: 'Erreur lors du chargement des transactions',
        isLoading: false,
      );
    }
  }

  Future<void> makeTransfer({
    required String recipientPhone,
    required double amount,
    required String description,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // TODO: Implement actual transfer API call
      final response = await ApiService().post('/transactions/transfer', data: {
        'recipientPhone': recipientPhone,
        'amount': amount,
        'description': description,
      });

      // Mock successful transfer
      final newTransaction = Transaction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: 'user1',
        type: TransactionType.transfer,
        amount: amount,
        description: description,
        recipientPhone: recipientPhone,
        status: TransactionStatus.completed,
        createdAt: DateTime.now(),
      );

      state = state.copyWith(
        transactions: [newTransaction, ...state.transactions],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        error: 'Erreur lors du transfert',
        isLoading: false,
      );
    }
  }

  Future<void> makePayment({
    required String serviceType,
    required double amount,
    required String reference,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // TODO: Implement actual payment API call
      final response = await ApiService().post('/transactions/payment', data: {
        'serviceType': serviceType,
        'amount': amount,
        'reference': reference,
      });

      // Mock successful payment
      final newTransaction = Transaction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: 'user1',
        type: TransactionType.payment,
        amount: amount,
        description: 'Paiement $serviceType',
        status: TransactionStatus.completed,
        createdAt: DateTime.now(),
      );

      state = state.copyWith(
        transactions: [newTransaction, ...state.transactions],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        error: 'Erreur lors du paiement',
        isLoading: false,
      );
    }
  }

  Future<void> rechargeWallet({
    required String method,
    required double amount,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // TODO: Implement actual recharge API call
      final response = await ApiService().post('/transactions/recharge', data: {
        'method': method,
        'amount': amount,
      });

      // Mock successful recharge
      final newTransaction = Transaction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: 'user1',
        type: TransactionType.recharge,
        amount: amount,
        description: 'Recharge via $method',
        status: TransactionStatus.completed,
        createdAt: DateTime.now(),
      );

      state = state.copyWith(
        transactions: [newTransaction, ...state.transactions],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        error: 'Erreur lors de la recharge',
        isLoading: false,
      );
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}