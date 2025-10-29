import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/language_service.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'exam_screen.dart';

class ExamLanguageSelectionScreen extends StatelessWidget {
  const ExamLanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageService>(
      builder: (context, languageService, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(languageService.translate('exam_page')),
            actions: [
              Container(
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(
                  languageService.translate('instructions'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          body: GradientContainer(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.0,
                  children: [
                    _buildLanguageCard(
                      context,
                      languageService,
                      'Kinyarwanda',
                      'kinyarwanda',
                      Icons.flag,
                      Colors.green,
                    ),
                    _buildLanguageCard(
                      context,
                      languageService,
                      'English',
                      'english',
                      Icons.flag,
                      Colors.blue,
                    ),
                    _buildLanguageCard(
                      context,
                      languageService,
                      'Français',
                      'french',
                      Icons.flag,
                      Colors.red,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLanguageCard(
    BuildContext context,
    LanguageService languageService,
    String languageName,
    String languageCode,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: InkWell(
        onTap: () {
          // Set exam language and navigate to exam
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ExamScreen(),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Icon(
                  icon,
                  size: 30,
                  color: color,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                languageName,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}