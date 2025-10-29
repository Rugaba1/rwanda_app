import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/language_service.dart';
import '../services/user_service.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/app_drawer.dart';
import '../widgets/custom_bottom_nav.dart';
import 'profile_screen.dart';
import 'exam_list_screen.dart';
import 'community_screen.dart';

class NewDashboardScreen extends StatefulWidget {
  const NewDashboardScreen({super.key});

  @override
  State<NewDashboardScreen> createState() => _NewDashboardScreenState();
}

class _NewDashboardScreenState extends State<NewDashboardScreen> {
  int _currentDrawerIndex = 0;
  int _currentBottomNavIndex = 0;

  final List<DashboardFeature> _features = [
    DashboardFeature(
      title: 'exams',
      subtitle: 'Practice traffic exams',
      icon: Icons.quiz,
      color: AppColors.secondary,
      route: '/exam',
    ),
    DashboardFeature(
      title: 'online_school',
      subtitle: 'Learn traffic rules',
      icon: Icons.school,
      color: AppColors.warning,
      route: '/school',
    ),
    DashboardFeature(
      title: 'igazette',
      subtitle: 'Traffic violations',
      icon: Icons.warning,
      color: AppColors.error,
      route: '/violations',
    ),
    DashboardFeature(
      title: 'whatsapp_group',
      subtitle: 'Join community',
      icon: Icons.group,
      color: AppColors.success,
      route: '/community',
    ),
    DashboardFeature(
      title: 'share',
      subtitle: 'Share with friends',
      icon: Icons.share,
      color: AppColors.accent,
      route: '/share',
    ),
    DashboardFeature(
      title: 'prayer',
      subtitle: 'Daily prayers',
      icon: Icons.favorite,
      color: AppColors.primary,
      route: '/prayer',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer2<LanguageService, UserService>(
      builder: (context, languageService, userService, child) {
        return Scaffold(
          appBar: _buildAppBar(languageService),
          drawer: AppDrawer(
            currentIndex: _currentDrawerIndex,
            onNavigate: (index) {
              setState(() {
                _currentDrawerIndex = index;
              });
            },
          ),
          body: _buildBody(),
          bottomNavigationBar: CustomBottomNav(
            currentIndex: _currentBottomNavIndex,
            onTap: (index) {
              setState(() {
                _currentBottomNavIndex = index;
                _currentDrawerIndex = index; // Sync with drawer
              });
            },
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(LanguageService languageService) {
    return AppBar(
      title: Text(
        languageService.translate('app_name'),
        style: const TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: Colors.transparent,
      elevation: 0,
      foregroundColor: AppColors.textPrimary,
      leading: Builder(
        builder: (context) => IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(languageService.translate('feature_coming_soon')),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildBody() {
    switch (_currentBottomNavIndex) {
      case 0:
        return _buildHomeTab();
      case 1:
        return _buildExamTab();
      case 2:
        return _buildCommunityTab();
      case 3:
        return _buildProfileTab();
      default:
        return _buildHomeTab();
    }
  }

  Widget _buildHomeTab() {
    return Consumer2<LanguageService, UserService>(
      builder: (context, languageService, userService, child) {
        return GradientContainer(
          child: SafeArea(
            child: Column(
              children: [
                _buildHeader(languageService, userService),
                Expanded(
                  child: _buildMainContent(languageService),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(LanguageService languageService, UserService userService) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  languageService.translate('good_${_getTimeOfDay().toLowerCase()}'),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  userService.userProfile?.fullName ?? languageService.translate('guest'),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
            ProfileAvatar(
              name: userService.userProfile?.fullName ?? languageService.translate('guest'),
              size: 50,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProfileScreen()),
                );
              },
            ),
        ],
      ),
    );
  }

  String _getTimeOfDay() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning';
    if (hour < 17) return 'Afternoon';
    return 'Evening';
  }

  Widget _buildMainContent(LanguageService languageService) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildQuickStats(languageService),
          const SizedBox(height: 24),
          _buildFeaturesSection(languageService),
          const SizedBox(height: 24),
          _buildRecentActivity(languageService),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildQuickStats(LanguageService languageService) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: _buildStatItem(
                languageService.translate('exams_taken'),
                '12',
                Icons.quiz,
                AppColors.secondary,
              ),
            ),
            Container(
              width: 1,
              height: 40,
              color: AppColors.border,
            ),
            Expanded(
              child: _buildStatItem(
                languageService.translate('score_average'),
                '85%',
                Icons.trending_up,
                AppColors.success,
              ),
            ),
            Container(
              width: 1,
              height: 40,
              color: AppColors.border,
            ),
            Expanded(
              child: _buildStatItem(
                languageService.translate('streak'),
                '7 days',
                Icons.local_fire_department,
                AppColors.warning,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(
            icon,
            size: 20,
            color: color,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildFeaturesSection(LanguageService languageService) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              languageService.translate('features'),
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            TextButton(
              onPressed: () {
                // Show all features
              },
              child: Text(languageService.translate('view_all')),
            ),
          ],
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.1,
          ),
          itemCount: _features.length,
          itemBuilder: (context, index) {
            final feature = _features[index];
            return FeatureCard(
              title: languageService.translate(feature.title),
              subtitle: feature.subtitle,
              icon: feature.icon,
              iconColor: feature.color,
              onTap: () => _handleFeatureTap(feature, languageService),
            );
          },
        ),
      ],
    );
  }

  Widget _buildRecentActivity(LanguageService languageService) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          languageService.translate('recent_activity'),
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              _buildActivityItem(
                'Completed Traffic Laws Exam',
                'Score: 90%',
                Icons.check_circle,
                AppColors.success,
                '2 hours ago',
              ),
              const Divider(),
              _buildActivityItem(
                'Studied Road Signs Chapter',
                '45 minutes',
                Icons.school,
                AppColors.warning,
                '1 day ago',
              ),
              const Divider(),
              _buildActivityItem(
                'Joined WhatsApp Group',
                'Traffic Rules Discussion',
                Icons.group,
                AppColors.secondary,
                '3 days ago',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActivityItem(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    String time,
  ) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(
          icon,
          size: 20,
          color: color,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(subtitle),
      trailing: Text(
        time,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppColors.textMuted,
        ),
      ),
    );
  }

  Widget _buildExamTab() {
    return const ExamListScreen();
  }

  Widget _buildCommunityTab() {
    return const CommunityScreen();
  }

  Widget _buildProfileTab() {
    return const ProfileScreen();
  }

  void _handleFeatureTap(DashboardFeature feature, LanguageService languageService) {
    switch (feature.title) {
      case 'exams':
        setState(() {
          _currentBottomNavIndex = 1;
          _currentDrawerIndex = 1;
        });
        break;
      case 'share':
        _showShareDialog(languageService);
        break;
      default:
        _showFeatureDialog(languageService.translate(feature.title));
    }
  }

  void _showFeatureDialog(String feature) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(feature),
          content: Text('$feature feature is coming soon! Stay tuned for updates.'),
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

  void _showShareDialog(LanguageService languageService) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(languageService.translate('share_app')),
          content: const Text('Share this amazing traffic rules app with your friends and family!'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            PrimaryButton(
              text: 'Share',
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
}

class DashboardFeature {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String route;

  DashboardFeature({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.route,
  });
}