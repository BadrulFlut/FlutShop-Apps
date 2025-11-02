import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../user/user_management_screen.dart';
import '../widgets/custom_appbar_widget.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  static const String routeName = '/settings';

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _handleLogout() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Logout',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Apakah Anda yakin ingin logout?',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'Batal',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.fontSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              'Logout',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.lightError,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await authProvider.logout();
      if (mounted) {
        context.go('/auth');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: CustomAppBarWidget(
        title: Text(
          'Settings',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.fontPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        foregroundColor: AppColors.fontPrimary,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: AppColors.borderPrimary,
            height: 1,
            width: double.infinity,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Consumer<AuthProvider>(
              builder: (context, authProvider, child) {
                final isAdminOrSuperAdmin = authProvider.isAdminOrSuperAdmin;
                return Column(
                  children: [
                    if (isAdminOrSuperAdmin)
                      _buildSection(
                        icon: PhosphorIconsRegular.users,
                        title: 'Management',
                        children: [
                          _buildMenuItem(
                            title: 'User Management',
                            onTap: () {
                              context.push(UserManagementScreen.routeName);
                            },
                          ),
                        ],
                      ),
                    _buildSection(
                      icon: PhosphorIconsRegular.user,
                      title: 'Account',
                      children: [
                        _buildMenuItem(
                          title: 'Edit profile',
                          onTap: () {
                            // TODO: Implement later
                          },
                        ),
                        _buildMenuItem(
                          title: 'Change password',
                          onTap: () {
                            // TODO: Implement later
                          },
                        ),
                        _buildMenuItem(
                          title: 'Facebook',
                          onTap: () {
                            // TODO: Implement later
                          },
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
            _buildSection(
              icon: PhosphorIconsRegular.squaresFour,
              title: 'More',
              children: [
                _buildMenuItem(
                  title: 'Language',
                  onTap: () {
                    // TODO: Implement later
                  },
                ),
                _buildMenuItem(
                  title: 'Country',
                  onTap: () {
                    // TODO: Implement later
                  },
                ),
              ],
            ),
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildLogoutButton(),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Icon(icon, size: 20, color: AppColors.fontPrimary),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.fontPrimary,
                ),
              ),
            ],
          ),
        ),
        ...children,
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildMenuItem({required String title, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.fontSecondary),
            ),
            Icon(
              PhosphorIconsRegular.caretRight,
              size: 20,
              color: AppColors.fontSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return OutlinedButton(
          onPressed: authProvider.isLoading ? null : _handleLogout,
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
            side: BorderSide(color: AppColors.primaryBase),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            backgroundColor: Colors.transparent,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (authProvider.isLoading)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primaryBase,
                  ),
                )
              else ...[
                Icon(
                  PhosphorIconsRegular.arrowRight,
                  size: 20,
                  color: AppColors.primaryBase,
                ),
                const SizedBox(width: 8),
                Text(
                  'Logout',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.primaryBase,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
