import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final _messageController = TextEditingController();
  String _selectedCategory = 'general';

  final List<Map<String, dynamic>> _categories = [
    {'id': 'general', 'name': 'Général', 'icon': Icons.help_outline},
    {'id': 'transaction', 'name': 'Transaction', 'icon': Icons.swap_horiz},
    {'id': 'payment', 'name': 'Paiement', 'icon': Icons.payment},
    {'id': 'account', 'name': 'Compte', 'icon': Icons.account_circle},
    {'id': 'security', 'name': 'Sécurité', 'icon': Icons.security},
    {'id': 'technical', 'name': 'Technique', 'icon': Icons.build},
  ];

  final List<Map<String, String>> _faqs = [
    {
      'question': 'Comment effectuer un transfert d\'argent ?',
      'answer': 'Allez dans l\'onglet Transfert, entrez le numéro de téléphone du destinataire, le montant et confirmez avec votre PIN.',
    },
    {
      'question': 'Comment recharger mon portefeuille ?',
      'answer': 'Utilisez l\'option Recharger dans le menu Portefeuille. Choisissez votre méthode de paiement préférée.',
    },
    {
      'question': 'Mes transactions sont-elles sécurisées ?',
      'answer': 'Oui, toutes les transactions utilisent un chiffrement de bout en bout et sont protégées par votre code PIN.',
    },
    {
      'question': 'Comment contacter le support ?',
      'answer': 'Vous pouvez nous contacter via ce formulaire, par téléphone au 33800 ou par email à support@smartpay.sn.',
    },
    {
      'question': 'Quels sont les frais de transaction ?',
      'answer': 'Les frais varient selon le type de transaction. Consultez notre grille tarifaire dans les paramètres.',
    },
  ];

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez entrer votre message'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // TODO: Implement send message API
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Message envoyé avec succès'),
        backgroundColor: AppColors.success,
      ),
    );

    _messageController.clear();
    setState(() => _selectedCategory = 'general');
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Text(
            'Support & Aide',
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
          bottom: const TabBar(
            tabs: [
              Tab(text: 'FAQ'),
              Tab(text: 'Contact'),
            ],
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondaryLight,
            indicatorColor: AppColors.primary,
          ),
        ),
        body: TabBarView(
          children: [
            // FAQ Tab
            _buildFAQTab(),

            // Contact Tab
            _buildContactTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildFAQTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _faqs.length,
      itemBuilder: (context, index) {
        final faq = _faqs[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ExpansionTile(
            title: Text(
              faq['question']!,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimaryLight,
              ),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  faq['answer']!,
                  style: const TextStyle(
                    color: AppColors.textSecondaryLight,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContactTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Quick Contact Options
          const Text(
            'Contact rapide',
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
                child: _buildContactCard(
                  icon: Icons.phone,
                  title: 'Appeler',
                  subtitle: '33800',
                  color: Colors.green,
                  onTap: () {
                    // TODO: Implement phone call
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildContactCard(
                  icon: Icons.email,
                  title: 'Email',
                  subtitle: 'support@smartpay.sn',
                  color: Colors.blue,
                  onTap: () {
                    // TODO: Implement email
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 32),

          // Contact Form
          const Text(
            'Envoyer un message',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                // Category Selection
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Catégorie',
                    border: OutlineInputBorder(),
                  ),
                  items: _categories.map<DropdownMenuItem<String>>((category) {
                    return DropdownMenuItem<String>(
                      value: category['id'] as String,
                      child: Row(
                        children: [
                          Icon(category['icon'] as IconData, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Text(category['name'] as String),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _selectedCategory = value!);
                  },
                ),

                const SizedBox(height: 16),

                // Message Input
                TextFormField(
                  controller: _messageController,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Votre message',
                    hintText: 'Décrivez votre problème ou votre question...',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 20),

                // Send Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _sendMessage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Envoyer le message',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Response Time Info
          Container(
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
                  Icons.access_time,
                  color: Colors.blue,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Nous répondons généralement sous 24h ouvrées. Pour les urgences, appelez le 33800.',
                    style: TextStyle(
                      color: AppColors.textSecondaryLight,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: color,
                size: 24,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondaryLight,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}