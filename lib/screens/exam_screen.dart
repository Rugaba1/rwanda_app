import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/language_service.dart';
import '../services/traffic_notification_service.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';

class ExamScreen extends StatefulWidget {
  const ExamScreen({super.key});

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> {
  int _currentQuestionIndex = 0;
  final Map<int, int> _selectedAnswers = {};
  bool _isExamStarted = false;

  final List<ExamQuestion> _questions = [
    ExamQuestion(
      question: "What is the maximum speed limit in urban areas in Rwanda?",
      options: ["30 km/h", "40 km/h", "50 km/h", "60 km/h"],
      correctAnswer: 2,
      explanation: "The maximum speed limit in urban areas in Rwanda is 50 km/h.",
    ),
    ExamQuestion(
      question: "When should you use headlights during the day?",
      options: ["Never", "Only in tunnels", "In bad weather conditions", "Always"],
      correctAnswer: 2,
      explanation: "Headlights should be used during bad weather conditions for better visibility.",
    ),
    ExamQuestion(
      question: "What does a red traffic light mean?",
      options: ["Proceed with caution", "Stop completely", "Yield to oncoming traffic", "Turn right only"],
      correctAnswer: 1,
      explanation: "A red traffic light means you must stop completely and wait.",
    ),
    ExamQuestion(
      question: "What is the minimum age to get a driving license in Rwanda?",
      options: ["16 years", "17 years", "18 years", "21 years"],
      correctAnswer: 2,
      explanation: "The minimum age to get a driving license in Rwanda is 18 years.",
    ),
    ExamQuestion(
      question: "When overtaking, you should:",
      options: ["Use the left lane", "Use the right lane", "Use any available lane", "Not overtake at all"],
      correctAnswer: 1,
      explanation: "When overtaking, you should use the right lane to safely pass other vehicles.",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageService>(
      builder: (context, languageService, child) {
        return GradientContainer(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: _isExamStarted ? _buildExamContent(languageService) : _buildStartScreen(languageService),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStartScreen(LanguageService languageService) {
    return Column(
      children: [
        const SizedBox(height: 40),
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: AppColors.primaryGradient,
            ),
            borderRadius: BorderRadius.circular(60),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(
            Icons.quiz,
            size: 60,
            color: Colors.white,
          ),
        ),
        
        const SizedBox(height: 30),
        
        Text(
          languageService.translate('traffic_rules_exam'),
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
        
        const SizedBox(height: 16),
        
        Text(
          languageService.translate('test_knowledge'),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
        
        const SizedBox(height: 40),
        
        // Exam Info Cards
        Expanded(
          child: ListView(
            children: [
              InfoCard(
                title: languageService.translate('questions'),
                content: '${_questions.length} multiple choice questions',
                icon: Icons.quiz,
              ),
              const SizedBox(height: 16),
              InfoCard(
                title: languageService.translate('time_limit'),
                content: languageService.translate('no_time_limit'),
                icon: Icons.timer,
              ),
              const SizedBox(height: 16),
              InfoCard(
                title: languageService.translate('passing_score'),
                content: languageService.translate('pass_requirement'),
                icon: Icons.check_circle,
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 20),
        
        PrimaryButton(
          text: languageService.translate('start_exam'),
          icon: Icons.play_arrow,
          onPressed: () {
            setState(() {
              _isExamStarted = true;
              _currentQuestionIndex = 0;
              _selectedAnswers.clear();
            });
          },
        ),
      ],
    );
  }

  Widget _buildExamContent(LanguageService languageService) {
    final question = _questions[_currentQuestionIndex];
    final progress = (_currentQuestionIndex + 1) / _questions.length;

    return Column(
      children: [
        // Progress Bar
        Row(
          children: [
            Text(
              '${languageService.translate('question_number')} ${_currentQuestionIndex + 1} ${languageService.translate('of')} ${_questions.length}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const Spacer(),
            Text(
              '${((progress * 100).round())}%',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 12),
        
        LinearProgressIndicator(
          value: progress,
          backgroundColor: AppColors.border,
          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
        ),
        
        const SizedBox(height: 40),
        
        // Question Card
        Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    question.question,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Answer Options
                  Expanded(
                    child: ListView.builder(
                      itemCount: question.options.length,
                      itemBuilder: (context, index) {
                        final isSelected = _selectedAnswers[_currentQuestionIndex] == index;
                        
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _selectedAnswers[_currentQuestionIndex] = index;
                              });
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isSelected 
                                    ? AppColors.primary.withOpacity(0.1)
                                    : AppColors.surfaceLight,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected ? AppColors.primary : AppColors.border,
                                  width: isSelected ? 2 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isSelected ? AppColors.primary : Colors.transparent,
                                      border: Border.all(
                                        color: isSelected ? AppColors.primary : AppColors.border,
                                        width: 2,
                                      ),
                                    ),
                                    child: isSelected
                                        ? const Icon(
                                            Icons.check,
                                            size: 16,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Text(
                                      question.options[index],
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                        color: isSelected ? AppColors.primary : AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        
        const SizedBox(height: 20),
        
        // Navigation Buttons
        Row(
          children: [
            if (_currentQuestionIndex > 0)
              Expanded(
                child: SecondaryButton(
                  text: languageService.translate('previous'),
                  icon: Icons.arrow_back,
                  onPressed: () {
                    setState(() {
                      _currentQuestionIndex--;
                    });
                  },
                ),
              ),
            
            if (_currentQuestionIndex > 0) const SizedBox(width: 16),
            
            Expanded(
              child: PrimaryButton(
                text: _currentQuestionIndex == _questions.length - 1 
                    ? languageService.translate('finish_exam')
                    : languageService.translate('next'),
                icon: _currentQuestionIndex == _questions.length - 1 
                    ? Icons.check 
                    : Icons.arrow_forward,
                onPressed: _selectedAnswers.containsKey(_currentQuestionIndex)
                    ? () {
                        if (_currentQuestionIndex == _questions.length - 1) {
                          _finishExam();
                        } else {
                          setState(() {
                            _currentQuestionIndex++;
                          });
                        }
                      }
                    : null,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _finishExam() {
    int correctAnswers = 0;
    for (int i = 0; i < _questions.length; i++) {
      if (_selectedAnswers[i] == _questions[i].correctAnswer) {
        correctAnswers++;
      }
    }

    final score = (correctAnswers / _questions.length * 100).round();
    final passed = score >= 80;
    
    // Send notification about exam completion
    final notificationService = Provider.of<TrafficNotificationService>(context, listen: false);
    notificationService.sendPracticeCompletedNotification(score);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Consumer<LanguageService>(
          builder: (context, languageService, child) {
            return AlertDialog(
              title: Text(passed ? languageService.translate('congratulations') : languageService.translate('try_again')),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    passed ? Icons.check_circle : Icons.cancel,
                    size: 64,
                    color: passed ? AppColors.success : AppColors.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${languageService.translate('your_score')}: $score%',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: passed ? AppColors.success : AppColors.error,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$correctAnswers ${languageService.translate('of')} ${_questions.length} ${languageService.translate('correct')}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    passed 
                        ? languageService.translate('passed_message')
                        : languageService.translate('failed_message'),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              actions: [
                if (!passed)
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _showAnswers(languageService);
                    },
                    child: Text(languageService.translate('review_answers')),
                  ),
                PrimaryButton(
                  text: passed ? languageService.translate('continue') : languageService.translate('retry'),
                  width: 100,
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() {
                      _isExamStarted = false;
                      _currentQuestionIndex = 0;
                      _selectedAnswers.clear();
                    });
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAnswers(LanguageService languageService) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(languageService.translate('answer_review')),
          content: SizedBox(
            width: double.maxFinite,
            height: 400,
            child: ListView.builder(
              itemCount: _questions.length,
              itemBuilder: (context, index) {
                final question = _questions[index];
                final userAnswer = _selectedAnswers[index];
                final isCorrect = userAnswer == question.correctAnswer;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Q${index + 1}: ${question.question}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${languageService.translate('your_answer')}: ${userAnswer != null ? question.options[userAnswer] : languageService.translate('not_answered')}',
                          style: TextStyle(
                            color: isCorrect ? AppColors.success : AppColors.error,
                          ),
                        ),
                        Text(
                          '${languageService.translate('correct_answer')}: ${question.options[question.correctAnswer]}',
                          style: const TextStyle(color: AppColors.success),
                        ),
                        if (!isCorrect) ...[
                          const SizedBox(height: 8),
                          Text(
                            question.explanation,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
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

class ExamQuestion {
  final String question;
  final List<String> options;
  final int correctAnswer;
  final String explanation;

  ExamQuestion({
    required this.question,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
  });
}