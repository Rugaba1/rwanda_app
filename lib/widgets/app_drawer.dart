import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/language_service.dart';
import '../services/user_service.dart';
import '../utils/app_theme.dart';
import '../screens/profile_screen.dart';
import '../screens/exam_list_screen.dart';
import '../screens/prayer_screen.dart';
import '../screens/about_app_screen.dart';
import 'common_widgets.dart';

class AppDrawer extends StatelessWidget {
  final Function(int)? onNavigate;
  final int? currentIndex;

  const AppDrawer({
    super.key,
    this.onNavigate,
    this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer2<LanguageService, UserService>(
      builder: (context, languageService, userService, child) {
        return Drawer(
          backgroundColor: AppColors.surface,
          child: Column(
            children: [
              _buildDrawerHeader(context, languageService, userService),
              Expanded(
                child: _buildMenuItems(context, languageService),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDrawerHeader(
    BuildContext context,
    LanguageService languageService,
    UserService userService,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            AppColors.secondary,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProfileAvatar(
            name: userService.userProfile?.fullName ?? languageService.translate('guest'),
            size: 70,
          ),
          const SizedBox(height: 16),
          Text(
            userService.userProfile?.fullName ?? languageService.translate('guest'),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            userService.userProfile?.phoneNumber ?? languageService.translate('guest_user'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItems(BuildContext context, LanguageService languageService) {
    final menuItems = [
      DrawerMenuItem(
        icon: Icons.home_rounded,
        title: languageService.translate('home'),
        onTap: () => _handleMenuTap(context, 0, () {
          if (onNavigate != null) onNavigate!(0);
        }),
        isSelected: currentIndex == 0,
      ),
      DrawerMenuItem(
        icon: Icons.quiz_rounded,
        title: languageService.translate('exam'),
        onTap: () => _handleMenuTap(context, 1, () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ExamListScreen()),
          );
        }),
        isSelected: currentIndex == 1,
      ),
      DrawerMenuItem(
        icon: Icons.person_rounded,
        title: languageService.translate('profile'),
        onTap: () => _handleMenuTap(context, 2, () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ProfileScreen()),
          );
        }),
        isSelected: currentIndex == 2,
      ),
      DrawerMenuItem(
        icon: Icons.share_rounded,
        title: languageService.translate('share_app'),
        onTap: () => _handleMenuTap(context, 3, () {
          _showShareDialog(context, languageService);
        }),
      ),
      DrawerMenuItem(
        icon: Icons.favorite_rounded,
        title: languageService.translate('prayer'),
        onTap: () => _handleMenuTap(context, 4, () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const PrayerScreen()),
          );
        }),
      ),
      DrawerMenuItem(
        icon: Icons.info_rounded,
        title: languageService.translate('about_app'),
        onTap: () => _handleMenuTap(context, 5, () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AboutAppScreen()),
          );
        }),
      ),
      const Divider(height: 32),
      DrawerMenuItem(
        icon: Icons.delete_rounded,
        title: languageService.translate('delete_account'),
        onTap: () => _handleMenuTap(context, 6, () {
          _showDeleteAccountDialog(context, languageService);
        }),
        isDestructive: true,
      ),
    ];

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: menuItems.map((item) {
        if (item is Widget) {
          return item;
        }
        return _buildMenuItem(item as DrawerMenuItem);
      }).toList(),
    );
  }

  Widget _buildMenuItem(DrawerMenuItem item) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: item.isSelected ? AppColors.primary.withOpacity(0.1) : Colors.transparent,
      ),
      child: ListTile(
        leading: Icon(
          item.icon,
          color: item.isDestructive
              ? AppColors.error
              : item.isSelected
                  ? AppColors.primary
                  : AppColors.textSecondary,
          size: 24,
        ),
        title: Text(
          item.title,
          style: TextStyle(
            color: item.isDestructive
                ? AppColors.error
                : item.isSelected
                    ? AppColors.primary
                    : AppColors.textPrimary,
            fontWeight: item.isSelected ? FontWeight.w600 : FontWeight.normal,
            fontSize: 16,
          ),
        ),
        onTap: item.onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
    );
  }

  void _handleMenuTap(BuildContext context, int index, VoidCallback action) {
    Navigator.pop(context); // Close drawer first
    Future.delayed(const Duration(milliseconds: 100), action);
  }

  void _showShareDialog(BuildContext context, LanguageService languageService) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.share, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(languageService.translate('share_app')),
            ],
          ),
          content: Text(languageService.translate('share_app_message')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(languageService.translate('cancel')),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                // TODO: Implement actual sharing functionality
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(languageService.translate('feature_coming_soon')),
                    backgroundColor: AppColors.primary,
                  ),
                );
              },
              icon: const Icon(Icons.share),
              label: Text(languageService.translate('share')),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteAccountDialog(BuildContext context, LanguageService languageService) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.warning, color: AppColors.error),
              const SizedBox(width: 8),
              Text(languageService.translate('delete_account')),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(languageService.translate('delete_account_warning')),
              const SizedBox(height: 8),
              Text(
                languageService.translate('delete_account_consequences'),
                style: TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(languageService.translate('cancel')),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _confirmDeleteAccount(context, languageService);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
              ),
              child: Text(languageService.translate('delete')),
            ),
          ],
        );
      },
    );
  }

  void _confirmDeleteAccount(BuildContext context, LanguageService languageService) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(languageService.translate('final_confirmation')),
          content: Text(languageService.translate('type_delete_to_confirm')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(languageService.translate('cancel')),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                // TODO: Implement actual account deletion
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(languageService.translate('feature_coming_soon')),
                    backgroundColor: AppColors.error,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
              ),
              child: Text(languageService.translate('confirm_delete')),
            ),
          ],
        );
      },
    );
  }
}

class DrawerMenuItem {
  final IconData? icon;
  final String title;
  final VoidCallback onTap;
  final bool isSelected;
  final bool isDestructive;

  DrawerMenuItem({
    this.icon,
    required this.title,
    required this.onTap,
    this.isSelected = false,
    this.isDestructive = false,
  });
}