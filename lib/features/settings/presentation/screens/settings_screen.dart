import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/providers/theme_provider.dart';
import '../../../../shared/routes/app_router.dart';
import 'security_settings_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _biometricEnabled = false;
  bool _notificationsEnabled = true;
  String _selectedLanguage = 'fr';

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final isDarkMode = themeMode == ThemeMode.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? AppColors.backgroundDark : Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: isDarkMode ? AppColors.surfaceDark : Colors.white,
        elevation: 0,
        title: Text(
          'Paramètres',
          style: TextStyle(
            color: isDarkMode ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDarkMode ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
          ),
          onPressed: () => AppRouter.goBack(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Section
            _buildSection(
              title: 'Profil',
              children: [
                _buildListTile(
                  icon: Icons.person,
                  title: 'Informations personnelles',
                  subtitle: 'Modifier vos informations',
                  onTap: () => AppRouter.goToProfile(),
                ),
                _buildListTile(
                  icon: Icons.security,
                  title: 'Sécurité',
                  subtitle: 'Mot de passe, authentification',
                  onTap: () {
                    // Navigate to security settings screen
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const SecuritySettingsScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 24),

            // App Settings
            _buildSection(
              title: 'Application',
              children: [
                _buildListTile(
                  icon: Icons.dark_mode,
                  title: 'Thème',
                  subtitle: themeMode == ThemeMode.dark ? 'Sombre' : 'Clair',
                  trailing: Switch(
                    value: themeMode == ThemeMode.dark,
                    onChanged: (value) {
                      ref.read(themeModeProvider.notifier).setThemeMode(
                        value ? ThemeMode.dark : ThemeMode.light,
                      );
                    },
                  ),
                ),
                _buildListTile(
                  icon: Icons.language,
                  title: 'Langue',
                  subtitle: _selectedLanguage == 'fr' ? 'Français' : 'English',
                  trailing: DropdownButton<String>(
                    value: _selectedLanguage,
                    items: const [
                      DropdownMenuItem(value: 'fr', child: Text('Français')),
                      DropdownMenuItem(value: 'en', child: Text('English')),
                    ],
                    onChanged: (value) {
                      setState(() => _selectedLanguage = value!);
                      // TODO: Implement language change
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Security Settings
            _buildSection(
              title: 'Sécurité',
              children: [
                _buildListTile(
                  icon: Icons.fingerprint,
                  title: 'Authentification biométrique',
                  subtitle: 'Utiliser empreinte ou visage',
                  trailing: Switch(
                    value: _biometricEnabled,
                    onChanged: (value) {
                      setState(() => _biometricEnabled = value);
                      // TODO: Implement biometric toggle
                    },
                  ),
                ),
                _buildListTile(
                  icon: Icons.notifications,
                  title: 'Notifications',
                  subtitle: 'Alertes et rappels',
                  trailing: Switch(
                    value: _notificationsEnabled,
                    onChanged: (value) {
                      setState(() => _notificationsEnabled = value);
                      // TODO: Implement notifications toggle
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Payment Settings
            _buildSection(
              title: 'Paiements',
              children: [
                _buildListTile(
                  icon: Icons.payment,
                  title: 'Méthodes de paiement',
                  subtitle: 'Gérer vos cartes et comptes',
                  onTap: () {
                    // TODO: Navigate to payment methods
                  },
                ),
                _buildListTile(
                  icon: Icons.qr_code,
                  title: 'QR Code personnel',
                  subtitle: 'Voir et partager votre QR',
                  onTap: () {
                    // TODO: Show personal QR code
                  },
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Support
            _buildSection(
              title: 'Support',
              children: [
                _buildListTile(
                  icon: Icons.help,
                  title: 'Aide & FAQ',
                  subtitle: 'Questions fréquentes',
                  onTap: () {
                    // TODO: Navigate to help
                  },
                ),
                _buildListTile(
                  icon: Icons.contact_support,
                  title: 'Contacter le support',
                  subtitle: 'Nous contacter',
                  onTap: () {
                    // TODO: Navigate to support
                  },
                ),
                _buildListTile(
                  icon: Icons.info,
                  title: 'À propos',
                  subtitle: 'Version 1.0.0',
                  onTap: () {
                    // TODO: Show about dialog
                  },
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Logout Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _showLogoutDialog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Se déconnecter',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimaryLight,
          ),
        ),
        const SizedBox(height: 16),
        Container(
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
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: AppColors.primary,
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimaryLight,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(
                color: AppColors.textSecondaryLight,
                fontSize: 12,
              ),
            )
          : null,
      trailing: trailing,
      onTap: onTap,
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Se déconnecter'),
        content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Implement logout
              AppRouter.goToLogin();
            },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.error,
            ),
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );
  }
}