import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/language_service.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';

class DisclaimerDialog extends StatelessWidget {
  final VoidCallback onAgree;

  const DisclaimerDialog({
    super.key,
    required this.onAgree,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageService>(
      builder: (context, languageService, child) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            languageService.translate('disclaimer'),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                languageService.translate('disclaimer_content'),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.error,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () {
                  // Open official document link
                },
                child: Text(
                  languageService.translate('official_document_link'),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.blue,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            PrimaryButton(
              text: languageService.translate('agree'),
              onPressed: () {
                Navigator.of(context).pop();
                onAgree();
              },
            ),
          ],
        );
      },
    );
  }

  static void show(BuildContext context, {required VoidCallback onAgree}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => DisclaimerDialog(onAgree: onAgree),
    );
  }
}