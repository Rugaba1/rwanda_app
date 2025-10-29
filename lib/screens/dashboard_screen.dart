import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/language_service.dart';
import '../services/user_service.dart';
import 'notification_settings_screen.dart';
import 'exam_language_selection_screen.dart';
import 'about_app_screen.dart';
import 'profile_screen.dart';
import 'prayer_screen.dart';
import 'contact_screen.dart';
import 'settings_screen.dart';
import 'community_screen.dart';
import 'igazeti_screen.dart';
import '../services/share_service.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<LanguageService, UserService>(
      builder: (context, languageService, userService, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(languageService.translate('dashboard')),
            backgroundColor: const Color(0xFF7B2CBF),
            actions: [
              Container(
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(
                  userService.userProfile?.fullName ?? languageService.translate('profile'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          drawer: _buildDrawer(context, languageService, userService),
          body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.purple.shade100,
              Colors.white,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
            childAspectRatio: 1.1,
            children: [
              _buildFeatureCard(
                context,
                title: languageService.translate('exams'),
                icon: Icons.quiz,
                iconColor: Colors.blue,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ExamLanguageSelectionScreen()),
                ),
              ),
              _buildFeatureCard(
                context,
                title: languageService.translate('online_school'),
                icon: Icons.school,
                iconColor: Colors.orange,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AboutAppScreen()),
                ),
              ),
              _buildFeatureCard(
                context,
                title: languageService.translate('igazette'),
                icon: Icons.warning,
                iconColor: Colors.red,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const IgazetiScreen()),
                ),
              ),
              _buildFeatureCard(
                context,
                title: languageService.translate('whatsapp_group'),
                icon: Icons.group,
                iconColor: Colors.green,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CommunityScreen()),
                ),
              ),
              _buildFeatureCard(
                context,
                title: languageService.translate('share'),
                icon: Icons.share,
                iconColor: Colors.teal,
                onTap: () => _shareApp(context, languageService),
              ),
              _buildFeatureCard(
                context,
                title: languageService.translate('register_action'),
                icon: Icons.app_registration,
                iconColor: Colors.blue,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProfileScreen()),
                ),
              ),
            ],
          ),
        ),
      ),
          bottomNavigationBar: _buildBottomNavBar(),
        );
      },
    );
  }

  Widget _buildFeatureCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Icon(
                  icon,
                  size: 30,
                  color: iconColor,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, LanguageService languageService, UserService userService) {
    return Drawer(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.purple.shade100,
              Colors.white,
            ],
          ),
        ),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const SizedBox(height: 50),
            _buildDrawerItem(
              context,
              icon: Icons.home,
              title: languageService.translate('home'),
              onTap: () => Navigator.pop(context),
            ),
            _buildDrawerItem(
              context,
              icon: Icons.quiz,
              title: languageService.translate('exam'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ExamLanguageSelectionScreen()),
              ),
            ),
            _buildDrawerItem(
              context,
              icon: Icons.person,
              title: languageService.translate('profile'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              ),
            ),
            _buildDrawerItem(
              context,
              icon: Icons.share,
              title: languageService.translate('share_app'),
              onTap: () => _shareApp(context, languageService),
            ),
            _buildDrawerItem(
              context,
              icon: Icons.book,
              title: languageService.translate('prayer'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PrayerScreen()),
              ),
            ),
            _buildDrawerItem(
              context,
              icon: Icons.info,
              title: languageService.translate('about_app'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AboutAppScreen()),
              ),
            ),
            _buildDrawerItem(
              context,
              icon: Icons.notifications,
              title: 'Notifications',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const NotificationSettingsScreen()),
              ),
            ),
            _buildDrawerItem(
              context,
              icon: Icons.settings,
              title: languageService.translate('settings'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              ),
            ),
            _buildDrawerItem(
              context,
              icon: Icons.delete,
              title: languageService.translate('delete_account'),
              onTap: () => _showDeleteAccountDialog(context, userService, languageService),
              isDestructive: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDestructive ? Colors.red : Colors.purple.shade600,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDestructive ? Colors.red : Colors.black87,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Builder(
        builder: (context) => Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildBottomNavItem(Icons.dashboard, true, () {}),
            _buildBottomNavItem(Icons.help_outline, false, () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ContactScreen()),
              );
            }),
            _buildBottomNavItem(Icons.notifications, false, () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const NotificationSettingsScreen()),
              );
            }),
            _buildBottomNavItem(Icons.local_police, false, () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AboutAppScreen()),
              );
            }),
            _buildBottomNavItem(Icons.person_outline, false, () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavItem(IconData icon, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isActive ? Colors.purple.shade100 : null,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: isActive ? Colors.purple.shade600 : Colors.grey,
          size: 28,
        ),
      ),
    );
  }

  void _showFeatureDialog(BuildContext context, String feature) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(feature),
          content: Text('$feature feature will be implemented here.'),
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
          title: Row(
            children: [
              const Icon(Icons.share, color: Color(0xFF7B2CBF)),
              const SizedBox(width: 12),
              Text(languageService.translate('share_app')),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Share Rwanda Traffic Rules App with your friends and family!'),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildShareButton(
                    'General',
                    Icons.share,
                    Colors.blue,
                    () async {
                      Navigator.pop(context);
                      final success = await ShareService().shareApp();
                      if (success) {
                        _showShareSuccess(context);
                      }
                    },
                  ),
                  _buildShareButton(
                    'WhatsApp',
                    Icons.chat,
                    Colors.green,
                    () async {
                      Navigator.pop(context);
                      final content = ShareService().getShareContent(ShareContentType.app);
                      final success = await ShareService().shareToWhatsApp(content['message']!);
                      if (success) {
                        _showShareSuccess(context);
                      }
                    },
                  ),
                  _buildShareButton(
                    'Invite',
                    Icons.people,
                    Colors.purple,
                    () async {
                      Navigator.pop(context);
                      final success = await ShareService().inviteFriends();
                      if (success) {
                        _showShareSuccess(context);
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildShareButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _showShareSuccess(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Thank you for sharing Rwanda Traffic Rules App!'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  void _showProfileDialog(BuildContext context, UserService userService, LanguageService languageService) {
    final profile = userService.userProfile;
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(languageService.translate('profile')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${languageService.translate('first_name')}: ${profile?.firstName ?? 'N/A'}'),
              const SizedBox(height: 8),
              Text('${languageService.translate('last_name')}: ${profile?.lastName ?? 'N/A'}'),
              const SizedBox(height: 8),
              Text('${languageService.translate('phone_number')}: ${profile?.phoneNumber ?? 'N/A'}'),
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

  void _showAboutDialog(BuildContext context, LanguageService languageService) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(languageService.translate('about_app')),
          content: const Text('Rwanda Traffic Rules App\nVersion 1.0'),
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

  void _showDeleteAccountDialog(BuildContext context, UserService userService, LanguageService languageService) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(languageService.translate('delete_account')),
          content: const Text('Are you sure you want to delete your account? This action cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                await userService.logout();
                if (context.mounted) {
                  Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
                }
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: Text(languageService.translate('delete_account')),
            ),
          ],
        );
      },
    );
  }
}