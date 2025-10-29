import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/language_service.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'exam_language_selection_screen.dart';

class ExamListScreen extends StatelessWidget {
  const ExamListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageService>(
      builder: (context, languageService, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(languageService.translate('exams')),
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
                child: Column(
                  children: [
                    // Free Exam Card
                    Card(
                      margin: const EdgeInsets.only(bottom: 20),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.primary, width: 2),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Exam image placeholder
                            Container(
                              width: double.infinity,
                              height: 200,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: AppColors.surfaceLight,
                                image: const DecorationImage(
                                  image: NetworkImage('https://images.unsplash.com/photo-1449824913935-59a10b8d2000?w=400'),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              '1. ${languageService.translate('free_exam')}',
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            PrimaryButton(
                              text: languageService.translate('start_exam'),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const ExamLanguageSelectionScreen(),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    // Premium Exam Card with Code Request
                    Card(
                      margin: const EdgeInsets.only(bottom: 20),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.secondary, width: 2),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Premium exam icon
                            Container(
                              width: double.infinity,
                              height: 120,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: Colors.blue.shade100,
                              ),
                              child: const Icon(
                                Icons.sync_alt,
                                size: 60,
                                color: Colors.blue,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              '2. ${languageService.translate('premium_exam')}',
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                languageService.translate('get_code_message'),
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.blue.shade700,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            SecondaryButton(
                              text: languageService.translate('request_code'),
                              onPressed: () => _showCodeRequestDialog(context, languageService),
                            ),
                          ],
                        ),
                      ),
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

  void _showCodeRequestDialog(BuildContext context, LanguageService languageService) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            languageService.translate('request_code'),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  languageService.translate('code_request_instructions'),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.blue.shade700,
                  ),
                ),
                const SizedBox(height: 16),
                
                // Phone numbers
                Row(
                  children: [
                    Text(
                      '${languageService.translate('phone')} 1: ',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const Text('0788659575'),
                    const Spacer(),
                    IconButton(
                      onPressed: () {
                        // Make phone call
                      },
                      icon: const Icon(Icons.phone, color: Colors.blue),
                    ),
                  ],
                ),
                
                Row(
                  children: [
                    Text(
                      '${languageService.translate('phone')} 2: ',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const Text('0728877442'),
                    const Spacer(),
                    IconButton(
                      onPressed: () {
                        // Make phone call
                      },
                      icon: const Icon(Icons.phone, color: Colors.blue),
                    ),
                  ],
                ),
                
                const SizedBox(height: 20),
                
                // USSD Code buttons
                PrimaryButton(
                  text: languageService.translate('get_code'),
                  backgroundColor: Colors.yellow.shade600,
                  textColor: Colors.black,
                  onPressed: () {
                    // Show USSD code options
                  },
                ),
                
                const SizedBox(height: 12),
                
                // USSD options
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () {
                      // Execute USSD code
                    },
                    child: Text(
                      '${languageService.translate('dial')} *182*8*1*329494*1500#\n${languageService.translate('for_ukwezi')}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 8),
                
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () {
                      // Execute USSD code
                    },
                    child: Text(
                      '${languageService.translate('dial')} *182*8*1*329494*5000#\n${languageService.translate('for_mtn')}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(languageService.translate('close')),
            ),
          ],
        );
      },
    );
  }
}