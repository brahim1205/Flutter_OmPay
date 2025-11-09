import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class PaymentMethod {
  final String id;
  final String name;
  final String type; // 'mobile_money', 'card', 'bank'
  final String provider;
  final String accountNumber;
  final bool isDefault;
  final bool isActive;

  const PaymentMethod({
    required this.id,
    required this.name,
    required this.type,
    required this.provider,
    required this.accountNumber,
    this.isDefault = false,
    this.isActive = true,
  });

  IconData get icon {
    switch (type) {
      case 'mobile_money':
        return Icons.phone_android;
      case 'card':
        return Icons.credit_card;
      case 'bank':
        return Icons.account_balance;
      default:
        return Icons.payment;
    }
  }

  Color get color {
    switch (provider.toLowerCase()) {
      case 'orange money':
        return Colors.orange;
      case 'wave':
        return Colors.blue;
      case 'visa':
        return Colors.blue.shade800;
      case 'mastercard':
        return Colors.red;
      default:
        return AppColors.primary;
    }
  }
}

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  final List<PaymentMethod> _paymentMethods = [
    const PaymentMethod(
      id: '1',
      name: 'Orange Money',
      type: 'mobile_money',
      provider: 'Orange Money',
      accountNumber: '+221771234567',
      isDefault: true,
      isActive: true,
    ),
    const PaymentMethod(
      id: '2',
      name: 'Wave',
      type: 'mobile_money',
      provider: 'Wave',
      accountNumber: '+221701234567',
      isDefault: false,
      isActive: true,
    ),
    const PaymentMethod(
      id: '3',
      name: 'Visa **** 1234',
      type: 'card',
      provider: 'Visa',
      accountNumber: '**** **** **** 1234',
      isDefault: false,
      isActive: true,
    ),
    const PaymentMethod(
      id: '4',
      name: 'Compte Bancaire',
      type: 'bank',
      provider: 'CBAO',
      accountNumber: 'SN123 4567 8901 2345',
      isDefault: false,
      isActive: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Méthodes de paiement',
          style: TextStyle(
            color: AppColors.textPrimaryLight,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: AppColors.textPrimaryLight,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.add,
              color: AppColors.primary,
            ),
            onPressed: _showAddPaymentMethodDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          // Info Card
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.blue.shade200,
              ),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: Colors.blue,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Gérez vos méthodes de paiement pour faciliter vos transactions.',
                    style: TextStyle(
                      color: AppColors.textSecondaryLight,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Payment Methods List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _paymentMethods.length,
              itemBuilder: (context, index) {
                final method = _paymentMethods[index];
                return _buildPaymentMethodCard(method);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodCard(PaymentMethod method) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showPaymentMethodOptions(method),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Icon
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: method.color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  method.icon,
                  color: method.color,
                  size: 24,
                ),
              ),

              const SizedBox(width: 16),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          method.name,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: method.isActive
                                ? AppColors.textPrimaryLight
                                : AppColors.textSecondaryLight,
                          ),
                        ),
                        if (method.isDefault) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'Par défaut',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      method.accountNumber,
                      style: TextStyle(
                        color: method.isActive
                            ? AppColors.textSecondaryLight
                            : Colors.grey,
                        fontSize: 14,
                      ),
                    ),
                    if (!method.isActive) ...[
                      const SizedBox(height: 4),
                      const Text(
                        'Méthode inactive',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Status and Menu
              Row(
                children: [
                  if (method.isActive)
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: 2,
                        ),
                      ),
                    )
                  else
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Colors.grey,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: 2,
                        ),
                      ),
                    ),
                  IconButton(
                    icon: const Icon(
                      Icons.more_vert,
                      color: AppColors.textSecondaryLight,
                    ),
                    onPressed: () => _showPaymentMethodOptions(method),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPaymentMethodOptions(PaymentMethod method) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: method.color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    method.icon,
                    color: method.color,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        method.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                      Text(
                        method.accountNumber,
                        style: const TextStyle(
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Options
            if (!method.isDefault)
              _buildOptionButton(
                icon: Icons.star_border,
                title: 'Définir par défaut',
                onTap: () => _setAsDefault(method),
              ),

            if (method.isActive)
              _buildOptionButton(
                icon: Icons.visibility_off,
                title: 'Désactiver',
                onTap: () => _toggleMethodStatus(method),
                color: Colors.orange,
              )
            else
              _buildOptionButton(
                icon: Icons.visibility,
                title: 'Activer',
                onTap: () => _toggleMethodStatus(method),
                color: Colors.green,
              ),

            _buildOptionButton(
              icon: Icons.delete,
              title: 'Supprimer',
              onTap: () => _deleteMethod(method),
              color: Colors.red,
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionButton({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    return InkWell(
      onTap: () {
        Navigator.of(context).pop();
        onTap();
      },
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        child: Row(
          children: [
            Icon(
              icon,
              color: color ?? AppColors.textPrimaryLight,
              size: 20,
            ),
            const SizedBox(width: 16),
            Text(
              title,
              style: TextStyle(
                color: color ?? AppColors.textPrimaryLight,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _setAsDefault(PaymentMethod method) {
    setState(() {
      for (int i = 0; i < _paymentMethods.length; i++) {
        _paymentMethods[i] = PaymentMethod(
          id: _paymentMethods[i].id,
          name: _paymentMethods[i].name,
          type: _paymentMethods[i].type,
          provider: _paymentMethods[i].provider,
          accountNumber: _paymentMethods[i].accountNumber,
          isDefault: _paymentMethods[i].id == method.id,
          isActive: _paymentMethods[i].isActive,
        );
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${method.name} défini comme méthode par défaut'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _toggleMethodStatus(PaymentMethod method) {
    final newStatus = !method.isActive;
    setState(() {
      final index = _paymentMethods.indexWhere((m) => m.id == method.id);
      if (index != -1) {
        _paymentMethods[index] = PaymentMethod(
          id: method.id,
          name: method.name,
          type: method.type,
          provider: method.provider,
          accountNumber: method.accountNumber,
          isDefault: method.isDefault,
          isActive: newStatus,
        );
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          newStatus
              ? '${method.name} activé'
              : '${method.name} désactivé',
        ),
        backgroundColor: newStatus ? AppColors.success : Colors.orange,
      ),
    );
  }

  void _deleteMethod(PaymentMethod method) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la méthode'),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer ${method.name} ? Cette action est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() {
                _paymentMethods.removeWhere((m) => m.id == method.id);
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${method.name} supprimé'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  void _showAddPaymentMethodDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter une méthode'),
        content: const Text(
          'Cette fonctionnalité sera bientôt disponible. Vous pourrez ajouter des cartes bancaires et comptes mobiles.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}