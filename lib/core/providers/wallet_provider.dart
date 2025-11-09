import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';

final walletProvider = StateNotifierProvider<WalletNotifier, WalletState>((ref) {
  return WalletNotifier();
});

class WalletState {
  final double balance;
  final bool isLoading;
  final String? error;
  final List<Map<String, dynamic>> recentActivity;

  WalletState({
    this.balance = 0.0,
    this.isLoading = false,
    this.error,
    this.recentActivity = const [],
  });

  WalletState copyWith({
    double? balance,
    bool? isLoading,
    String? error,
    List<Map<String, dynamic>>? recentActivity,
  }) {
    return WalletState(
      balance: balance ?? this.balance,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      recentActivity: recentActivity ?? this.recentActivity,
    );
  }
}

class WalletNotifier extends StateNotifier<WalletState> {
  WalletNotifier() : super(WalletState()) {
    loadWalletData();
  }

  Future<void> loadWalletData() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // TODO: Implement actual wallet API call
      final response = await ApiService().get('/wallet/balance');

      // Mock data
      state = state.copyWith(
        balance: 125000.0, // 125,000 FCFA
        isLoading: false,
        recentActivity: [
          {
            'type': 'credit',
            'amount': 50000.0,
            'description': 'Recharge Orange Money',
            'date': DateTime.now().subtract(const Duration(hours: 2)),
          },
          {
            'type': 'debit',
            'amount': 25000.0,
            'description': 'Transfert vers Fatou Sow',
            'date': DateTime.now().subtract(const Duration(hours: 4)),
          },
          {
            'type': 'debit',
            'amount': 15000.0,
            'description': 'Paiement SENELEC',
            'date': DateTime.now().subtract(const Duration(hours: 6)),
          },
        ],
      );
    } catch (e) {
      state = state.copyWith(
        error: 'Erreur lors du chargement du portefeuille',
        isLoading: false,
      );
    }
  }

  Future<void> rechargeWallet({
    required String method,
    required double amount,
    String? phoneNumber,
    String? cardNumber,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // TODO: Implement actual recharge API call
      final response = await ApiService().post('/wallet/recharge', data: {
        'method': method,
        'amount': amount,
        'phoneNumber': phoneNumber,
        'cardNumber': cardNumber,
      });

      // Mock successful recharge
      state = state.copyWith(
        balance: state.balance + amount,
        isLoading: false,
        recentActivity: [
          {
            'type': 'credit',
            'amount': amount,
            'description': 'Recharge via $method',
            'date': DateTime.now(),
          },
          ...state.recentActivity,
        ],
      );
    } catch (e) {
      state = state.copyWith(
        error: 'Erreur lors de la recharge',
        isLoading: false,
      );
    }
  }

  Future<void> withdrawMoney({
    required double amount,
    required String agentCode,
  }) async {
    if (amount > state.balance) {
      state = state.copyWith(
        error: 'Solde insuffisant',
        isLoading: false,
      );
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      // TODO: Implement actual withdrawal API call
      final response = await ApiService().post('/wallet/withdraw', data: {
        'amount': amount,
        'agentCode': agentCode,
      });

      // Mock successful withdrawal
      state = state.copyWith(
        balance: state.balance - amount,
        isLoading: false,
        recentActivity: [
          {
            'type': 'debit',
            'amount': amount,
            'description': 'Retrait via agent',
            'date': DateTime.now(),
          },
          ...state.recentActivity,
        ],
      );
    } catch (e) {
      state = state.copyWith(
        error: 'Erreur lors du retrait',
        isLoading: false,
      );
    }
  }

  Future<void> transferMoney({
    required String recipientPhone,
    required double amount,
    required String description,
  }) async {
    if (amount > state.balance) {
      state = state.copyWith(
        error: 'Solde insuffisant',
        isLoading: false,
      );
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      // TODO: Implement actual transfer API call
      final response = await ApiService().post('/wallet/transfer', data: {
        'recipientPhone': recipientPhone,
        'amount': amount,
        'description': description,
      });

      // Mock successful transfer
      state = state.copyWith(
        balance: state.balance - amount,
        isLoading: false,
        recentActivity: [
          {
            'type': 'debit',
            'amount': amount,
            'description': 'Transfert vers $recipientPhone',
            'date': DateTime.now(),
          },
          ...state.recentActivity,
        ],
      );
    } catch (e) {
      state = state.copyWith(
        error: 'Erreur lors du transfert',
        isLoading: false,
      );
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}