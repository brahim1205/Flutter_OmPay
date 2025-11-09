import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/routes/app_router.dart';
import '../widgets/wallet_balance_card.dart';
import '../widgets/wallet_action_card.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  // Mock data - TODO: Replace with real data from API
  final double _balance = 125000.50;
  final List<Map<String, dynamic>> _recentActivities = [
    {
      'type': 'recharge',
      'title': 'Recharge Orange Money',
      'amount': 50000.0,
      'date': DateTime.now().subtract(const Duration(hours: 2)),
      'status': 'success',
    },
    {
      'type': 'withdrawal',
      'title': 'Retrait chez agent',
      'amount': 25000.0,
      'date': DateTime.now().subtract(const Duration(days: 1)),
      'status': 'success',
    },
    {
      'type': 'transfer',
      'title': 'Transfert envoyé',
      'amount': 15000.0,
      'date': DateTime.now().subtract(const Duration(days: 2)),
      'status': 'success',
    },
  ];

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
          'Mon Portefeuille',
          style: TextStyle(
            color: AppColors.textPrimaryLight,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.history,
              color: AppColors.primary,
            ),
            onPressed: () => AppRouter.goToTransactionHistory(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Balance Card
            WalletBalanceCard(balance: _balance),

            const SizedBox(height: 24),

            // Quick Actions
            const Text(
              'Actions rapides',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: WalletActionCard(
                    icon: Icons.add_circle,
                    title: 'Recharger',
                    subtitle: 'Créditer mon compte',
                    color: AppColors.success,
                    onTap: () => AppRouter.goToRecharge(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: WalletActionCard(
                    icon: Icons.remove_circle,
                    title: 'Retirer',
                    subtitle: 'Récupérer mes fonds',
                    color: Colors.purple,
                    onTap: () {
                      // TODO: Navigate to withdrawal screen
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Payment Methods
            const Text(
              'Moyens de paiement',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 16),
            _buildPaymentMethods(),

            const SizedBox(height: 32),

            // Recent Activity
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Activité récente',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimaryLight,
                  ),
                ),
                TextButton(
                  onPressed: () => AppRouter.goToTransactionHistory(),
                  child: const Text(
                    'Voir tout',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildRecentActivity(),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethods() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.borderLight,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          _buildPaymentMethodItem(
            icon: Icons.phone_android,
            title: 'Orange Money',
            subtitle: 'Paiement mobile',
            isConnected: true,
          ),
          const Divider(height: 16),
          _buildPaymentMethodItem(
            icon: Icons.account_balance,
            title: 'Carte bancaire',
            subtitle: 'Visa, Mastercard',
            isConnected: false,
          ),
          const Divider(height: 16),
          _buildPaymentMethodItem(
            icon: Icons.business,
            title: 'Virement bancaire',
            subtitle: 'Depuis votre banque',
            isConnected: false,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isConnected,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isConnected ? AppColors.primary.withOpacity(0.1) : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: isConnected ? AppColors.primary : Colors.grey,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondaryLight,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: isConnected ? AppColors.success.withOpacity(0.1) : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            isConnected ? 'Connecté' : 'Non connecté',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: isConnected ? AppColors.success : Colors.grey,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentActivity() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _recentActivities.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final activity = _recentActivities[index];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppColors.borderLight,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: _getActivityColor(activity['type']).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  _getActivityIcon(activity['type']),
                  color: _getActivityColor(activity['type']),
                  size: 16,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activity['title'],
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                    Text(
                      _formatDate(activity['date']),
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${activity['type'] == 'recharge' || activity['type'] == 'transfer' ? '+' : '-'}${activity['amount'].toStringAsFixed(0)} FCFA',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: activity['type'] == 'recharge' || activity['type'] == 'transfer'
                      ? AppColors.success
                      : AppColors.error,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getActivityColor(String type) {
    switch (type) {
      case 'recharge':
        return AppColors.success;
      case 'withdrawal':
        return Colors.purple;
      case 'transfer':
        return AppColors.primary;
      default:
        return Colors.grey;
    }
  }

  IconData _getActivityIcon(String type) {
    switch (type) {
      case 'recharge':
        return Icons.add;
      case 'withdrawal':
        return Icons.remove;
      case 'transfer':
        return Icons.send;
      default:
        return Icons.help;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Hier';
    } else if (difference.inDays < 7) {
      return 'Il y a ${difference.inDays} jours';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}