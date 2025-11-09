import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/models/transaction.dart';
import '../widgets/transaction_filter_chip.dart';
import '../widgets/transaction_list_item.dart';

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() => _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  String _selectedFilter = 'Tous';
  final List<String> _filters = ['Tous', 'Transferts', 'Paiements', 'Recharges', 'Retraits'];

  // Mock data - TODO: Replace with real data from API
  final List<Transaction> _allTransactions = [
    Transaction(
      id: '1',
      userId: 'user1',
      type: TransactionType.transfer,
      amount: 25000,
      description: 'Transfert vers Marie',
      recipientPhone: '+221771234567',
      recipientName: 'Marie Dupont',
      status: TransactionStatus.completed,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    Transaction(
      id: '2',
      userId: 'user1',
      type: TransactionType.payment,
      amount: 15000,
      description: 'Paiement électricité',
      status: TransactionStatus.completed,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    Transaction(
      id: '3',
      userId: 'user1',
      type: TransactionType.recharge,
      amount: 50000,
      description: 'Recharge Orange Money',
      status: TransactionStatus.completed,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    Transaction(
      id: '4',
      userId: 'user1',
      type: TransactionType.withdrawal,
      amount: 10000,
      description: 'Retrait chez agent',
      status: TransactionStatus.pending,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    Transaction(
      id: '5',
      userId: 'user1',
      type: TransactionType.transfer,
      amount: 30000,
      description: 'Transfert vers Ahmed',
      recipientPhone: '+221781234567',
      recipientName: 'Ahmed Diallo',
      status: TransactionStatus.completed,
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
    Transaction(
      id: '6',
      userId: 'user1',
      type: TransactionType.payment,
      amount: 8000,
      description: 'Paiement internet',
      status: TransactionStatus.failed,
      createdAt: DateTime.now().subtract(const Duration(days: 7)),
    ),
  ];

  List<Transaction> get _filteredTransactions {
    if (_selectedFilter == 'Tous') {
      return _allTransactions;
    }

    return _allTransactions.where((transaction) {
      switch (_selectedFilter) {
        case 'Transferts':
          return transaction.type == TransactionType.transfer;
        case 'Paiements':
          return transaction.type == TransactionType.payment;
        case 'Recharges':
          return transaction.type == TransactionType.recharge;
        case 'Retraits':
          return transaction.type == TransactionType.withdrawal;
        default:
          return true;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimaryLight),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Historique des transactions',
          style: TextStyle(
            color: AppColors.textPrimaryLight,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.filter_list,
              color: AppColors.primary,
            ),
            onPressed: () {
              // TODO: Show advanced filter dialog
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter chips
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: _filters.map((filter) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: TransactionFilterChip(
                      label: filter,
                      isSelected: _selectedFilter == filter,
                      onSelected: () {
                        setState(() => _selectedFilter = filter);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // Transaction list
          Expanded(
            child: _filteredTransactions.isEmpty
                ? _buildEmptyState()
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredTransactions.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      return TransactionListItem(
                        transaction: _filteredTransactions[index],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.receipt_long,
              size: 40,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Aucune transaction trouvée',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Vos transactions apparaîtront ici',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondaryLight,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}