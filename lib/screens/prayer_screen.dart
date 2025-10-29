import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/language_service.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';

class PrayerScreen extends StatefulWidget {
  const PrayerScreen({super.key});

  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen> {
  int _selectedPrayerIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageService>(
      builder: (context, languageService, child) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(languageService.translate('prayer')),
            elevation: 0,
            backgroundColor: Colors.transparent,
            foregroundColor: AppColors.textPrimary,
          ),
          body: GradientContainer(
            child: SafeArea(
              child: Column(
                children: [
                  _buildPrayerTabs(languageService),
                  Expanded(
                    child: _buildPrayerContent(languageService),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPrayerTabs(LanguageService languageService) {
    final prayerTabs = [
      languageService.translate('daily_prayers'),
      languageService.translate('morning_prayer'),
      languageService.translate('evening_prayer'),
      languageService.translate('travel_prayer'),
    ];

    return Container(
      height: 50,
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: List.generate(prayerTabs.length, (index) {
          final isSelected = _selectedPrayerIndex == index;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedPrayerIndex = index;
                });
              },
              child: Container(
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(21),
                ),
                child: Center(
                  child: Text(
                    prayerTabs[index],
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textSecondary,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildPrayerContent(LanguageService languageService) {
    switch (_selectedPrayerIndex) {
      case 0:
        return _buildDailyPrayers(languageService);
      case 1:
        return _buildMorningPrayer(languageService);
      case 2:
        return _buildEveningPrayer(languageService);
      case 3:
        return _buildTravelPrayer(languageService);
      default:
        return _buildDailyPrayers(languageService);
    }
  }

  Widget _buildDailyPrayers(LanguageService languageService) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            languageService.translate('daily_prayers'),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 20),
          _buildPrayerCard(
            languageService.translate('before_driving'),
            languageService.translate('before_driving_prayer'),
            Icons.directions_car,
            AppColors.primary,
          ),
          const SizedBox(height: 16),
          _buildPrayerCard(
            languageService.translate('safe_journey'),
            languageService.translate('safe_journey_prayer'),
            Icons.shield,
            AppColors.success,
          ),
          const SizedBox(height: 16),
          _buildPrayerCard(
            languageService.translate('after_journey'),
            languageService.translate('after_journey_prayer'),
            Icons.home,
            AppColors.secondary,
          ),
        ],
      ),
    );
  }

  Widget _buildMorningPrayer(LanguageService languageService) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            languageService.translate('morning_prayer'),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 20),
          _buildPrayerCard(
            languageService.translate('morning_blessing'),
            languageService.translate('morning_blessing_text'),
            Icons.wb_sunny,
            AppColors.warning,
          ),
        ],
      ),
    );
  }

  Widget _buildEveningPrayer(LanguageService languageService) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            languageService.translate('evening_prayer'),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 20),
          _buildPrayerCard(
            languageService.translate('evening_gratitude'),
            languageService.translate('evening_gratitude_text'),
            Icons.nights_stay,
            AppColors.accent,
          ),
        ],
      ),
    );
  }

  Widget _buildTravelPrayer(LanguageService languageService) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            languageService.translate('travel_prayer'),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 20),
          _buildPrayerCard(
            languageService.translate('journey_protection'),
            languageService.translate('journey_protection_text'),
            Icons.airplanemode_active,
            AppColors.error,
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerCard(String title, String content, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(0.05),
              color.withOpacity(0.1),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: color.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Text(
                content,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  height: 1.6,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildActionButton(
                  Icons.volume_up,
                  'Listen',
                  color,
                  () {
                    // TODO: Implement text-to-speech
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Audio feature coming soon!')),
                    );
                  },
                ),
                _buildActionButton(
                  Icons.bookmark_border,
                  'Bookmark',
                  color,
                  () {
                    // TODO: Implement bookmark functionality
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Bookmarked!')),
                    );
                  },
                ),
                _buildActionButton(
                  Icons.share,
                  'Share',
                  color,
                  () {
                    // TODO: Implement share functionality
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Share feature coming soon!')),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}