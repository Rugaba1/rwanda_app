import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/language_service.dart';
import '../services/user_service.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'registration_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<LanguageService, UserService>(
      builder: (context, languageService, userService, child) {
        return GradientContainer(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Header
                  Text(
                    languageService.translate('profile'),
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Profile Avatar
                  ProfileAvatar(
                    name: userService.userProfile?.fullName ?? 'Guest',
                    size: 100,
                  ),

                  const SizedBox(height: 20),

                  // User Info
                  if (userService.userProfile != null) ...[
                    Text(
                      userService.userProfile!.fullName,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      userService.userProfile!.phoneNumber,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ] else ...[
                    Text(
                      'Guest User',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Please register to save your progress',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],

                  const SizedBox(height: 40),

                  // Profile Options
                  Expanded(
                    child: ListView(
                      children: [
                        _buildProfileOption(
                          context,
                          Icons.edit,
                          languageService.translate('edit_profile'),
                          () => _editProfile(
                            context,
                            userService,
                            languageService,
                          ),
                        ),
                        _buildProfileOption(
                          context,
                          Icons.language,
                          languageService.translate('choose_language'),
                          () => _showLanguageDialog(context, languageService),
                        ),
                        _buildProfileOption(
                          context,
                          Icons.info_outline,
                          languageService.translate('about_app'),
                          () => _showAboutDialog(context, languageService),
                        ),
                        _buildProfileOption(
                          context,
                          Icons.share,
                          languageService.translate('share_app'),
                          () => _shareApp(context, languageService),
                        ),
                        if (userService.isLoggedIn)
                          _buildProfileOption(
                            context,
                            Icons.logout,
                            'Logout',
                            () =>
                                _logout(context, userService, languageService),
                            isDestructive: true,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileOption(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: (isDestructive ? AppColors.error : AppColors.primary)
                .withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(
            icon,
            color: isDestructive ? AppColors.error : AppColors.primary,
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: isDestructive ? AppColors.error : AppColors.textPrimary,
          ),
        ),
        trailing: Icon(Icons.chevron_right, color: AppColors.textMuted),
        onTap: onTap,
      ),
    );
  }

  void _editProfile(
    BuildContext context,
    UserService userService,
    LanguageService languageService,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RegisterScreen()),
    );
  }

  void _showLanguageDialog(
    BuildContext context,
    LanguageService languageService,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(languageService.translate('choose_language')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: languageService.availableLanguages.map((language) {
              return ListTile(
                leading: Radio<String>(
                  value: language['code']!,
                  groupValue: languageService.currentLanguage,
                  onChanged: (value) async {
                    if (value != null) {
                      await languageService.setLanguage(value);
                      Navigator.pop(context);
                    }
                  },
                ),
                title: Text(language['name']!),
                onTap: () async {
                  await languageService.setLanguage(language['code']!);
                  Navigator.pop(context);
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  void _showAboutDialog(BuildContext context, LanguageService languageService) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(languageService.translate('about_app')),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Rwanda Traffic Rules App'),
              SizedBox(height: 8),
              Text('Version: 1.0.0'),
              SizedBox(height: 16),
              Text(
                'A comprehensive app for learning and practicing Rwanda traffic rules and regulations.',
              ),
              SizedBox(height: 16),
              Text('Features:'),
              Text('• Interactive exams'),
              Text('• Traffic rules guide'),
              Text('• Multi-language support'),
              Text('• Progress tracking'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _shareApp(BuildContext context, LanguageService languageService) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(languageService.translate('share_app')),
          content: const Text(
            'Share Rwanda Traffic Rules App with your friends and family!',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            PrimaryButton(
              text: languageService.translate('share'),
              width: 100,
              onPressed: () {
                Navigator.pop(context);
                // Implement actual sharing
              },
            ),
          ],
        );
      },
    );
  }

  void _logout(
    BuildContext context,
    UserService userService,
    LanguageService languageService,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text(
            'Are you sure you want to logout? Your progress will be saved.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            PrimaryButton(
              text: 'Logout',
              backgroundColor: AppColors.error,
              width: 100,
              onPressed: () async {
                await userService.logout();
                Navigator.pop(context);
                // Navigate back to language selection or splash
              },
            ),
          ],
        );
      },
    );
  }
}
