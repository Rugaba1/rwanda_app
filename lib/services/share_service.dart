import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class ShareService {
  static final ShareService _instance = ShareService._internal();
  factory ShareService() => _instance;
  ShareService._internal();

  // App information
  static const String appName = 'Rwanda Traffic Rules';
  static const String appDescription = 'Learn traffic rules, take practice exams, and stay updated with Rwanda traffic laws.';
  static const String appStoreUrl = 'https://play.google.com/store/apps/details?id=com.rwanda.trafficrules'; // Placeholder
  static const String websiteUrl = 'https://rwanda-traffic-rules.com'; // Placeholder

  // Share app with friends
  Future<bool> shareApp() async {
    try {
      const message = '''
🚗 Check out $appName! 📚

$appDescription

Perfect for:
✅ Learning Rwanda traffic rules
✅ Taking practice driving exams
✅ Staying updated with traffic laws
✅ Preparing for your driving test

Download now: $appStoreUrl

#RwandaTraffic #DrivingSafety #LearnToDrive
      ''';

      await Share.share(
        message,
        subject: 'Learn Traffic Rules with $appName',
      );

      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Error sharing app: $e');
      }
      return false;
    }
  }

  // Share exam score
  Future<bool> shareExamScore({
    required int score,
    required int totalQuestions,
    required bool passed,
  }) async {
    try {
      final percentage = ((score / totalQuestions) * 100).round();
      final status = passed ? 'PASSED' : 'NEEDS IMPROVEMENT';
      final emoji = passed ? '🎉' : '📚';
      
      final message = '''
$emoji Just completed my Rwanda Traffic Rules exam! $emoji

Score: $score/$totalQuestions ($percentage%)
Status: $status

${passed ? 
  'Ready for the real driving test! 🚗💨' : 
  'Time to study more and try again! 📖'}

Learning with $appName - the best way to master Rwanda traffic rules!

Download: $appStoreUrl

#RwandaTraffic #DrivingExam #TrafficRules #DrivingSafety
      ''';

      await Share.share(
        message,
        subject: 'My Traffic Rules Exam Score',
      );

      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Error sharing exam score: $e');
      }
      return false;
    }
  }

  // Share traffic tip
  Future<bool> shareTrafficTip(String tip) async {
    try {
      final message = '''
🚦 Traffic Safety Tip 🚦

$tip

Stay safe on Rwanda's roads! Learn more traffic tips with $appName.

Download: $appStoreUrl

#TrafficSafety #RwandaRoads #DrivingSafety #TrafficTips
      ''';

      await Share.share(
        message,
        subject: 'Important Traffic Safety Tip',
      );

      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Error sharing traffic tip: $e');
      }
      return false;
    }
  }

  // Share course completion
  Future<bool> shareCourseCompletion(String courseName) async {
    try {
      final message = '''
🎓 Course Completed! 🎓

Just finished "$courseName" in $appName!

Building my knowledge of Rwanda traffic rules one course at a time. 
Safe driving starts with proper education! 🚗

Join me in learning: $appStoreUrl

#TrafficEducation #RwandaTraffic #DrivingSafety #LearningJourney
      ''';

      await Share.share(
        message,
        subject: 'Completed Traffic Rules Course',
      );

      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Error sharing course completion: $e');
      }
      return false;
    }
  }

  // Share to specific social media platforms
  Future<bool> shareToWhatsApp(String message) async {
    try {
      final whatsappUrl = 'https://wa.me/?text=${Uri.encodeComponent(message)}';
      
      if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
        await launchUrl(Uri.parse(whatsappUrl), mode: LaunchMode.externalApplication);
        return true;
      }
      
      return false;
    } catch (e) {
      if (kDebugMode) {
        print('Error sharing to WhatsApp: $e');
      }
      return false;
    }
  }

  Future<bool> shareToFacebook(String message) async {
    try {
      final facebookUrl = 'https://www.facebook.com/sharer/sharer.php?u=${Uri.encodeComponent(websiteUrl)}&quote=${Uri.encodeComponent(message)}';
      
      if (await canLaunchUrl(Uri.parse(facebookUrl))) {
        await launchUrl(Uri.parse(facebookUrl), mode: LaunchMode.externalApplication);
        return true;
      }
      
      return false;
    } catch (e) {
      if (kDebugMode) {
        print('Error sharing to Facebook: $e');
      }
      return false;
    }
  }

  Future<bool> shareToTwitter(String message) async {
    try {
      final twitterUrl = 'https://twitter.com/intent/tweet?text=${Uri.encodeComponent(message)}&url=${Uri.encodeComponent(websiteUrl)}';
      
      if (await canLaunchUrl(Uri.parse(twitterUrl))) {
        await launchUrl(Uri.parse(twitterUrl), mode: LaunchMode.externalApplication);
        return true;
      }
      
      return false;
    } catch (e) {
      if (kDebugMode) {
        print('Error sharing to Twitter: $e');
      }
      return false;
    }
  }

  Future<bool> shareToLinkedIn(String message) async {
    try {
      final linkedinUrl = 'https://www.linkedin.com/sharing/share-offsite/?url=${Uri.encodeComponent(websiteUrl)}';
      
      if (await canLaunchUrl(Uri.parse(linkedinUrl))) {
        await launchUrl(Uri.parse(linkedinUrl), mode: LaunchMode.externalApplication);
        return true;
      }
      
      return false;
    } catch (e) {
      if (kDebugMode) {
        print('Error sharing to LinkedIn: $e');
      }
      return false;
    }
  }

  // Share via email
  Future<bool> shareViaEmail({
    required String subject,
    required String body,
    List<String>? recipients,
  }) async {
    try {
      final emailUrl = 'mailto:${recipients?.join(',') ?? ''}?subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}';
      
      if (await canLaunchUrl(Uri.parse(emailUrl))) {
        await launchUrl(Uri.parse(emailUrl), mode: LaunchMode.externalApplication);
        return true;
      }
      
      return false;
    } catch (e) {
      if (kDebugMode) {
        print('Error sharing via email: $e');
      }
      return false;
    }
  }

  // Share via SMS
  Future<bool> shareViaSMS(String message, {String? phoneNumber}) async {
    try {
      final smsUrl = 'sms:${phoneNumber ?? ''}?body=${Uri.encodeComponent(message)}';
      
      if (await canLaunchUrl(Uri.parse(smsUrl))) {
        await launchUrl(Uri.parse(smsUrl), mode: LaunchMode.externalApplication);
        return true;
      }
      
      return false;
    } catch (e) {
      if (kDebugMode) {
        print('Error sharing via SMS: $e');
      }
      return false;
    }
  }

  // Invite friends with referral message
  Future<bool> inviteFriends() async {
    try {
      const message = '''
🚗 Join me in learning Rwanda Traffic Rules! 📚

I've been using $appName to prepare for my driving test and it's amazing!

Features:
✅ Interactive practice exams
✅ Complete traffic law guide (IGAZETI)
✅ Daily safety tips & reminders
✅ Multi-language support (Kinyarwanda, English, French)
✅ Track your progress

Perfect for anyone learning to drive in Rwanda! 🇷🇼

Download now: $appStoreUrl

Let's make our roads safer together! 🛣️

#RwandaTraffic #DrivingSafety #LearnTogether
      ''';

      await Share.share(
        message,
        subject: 'Join me in learning Rwanda Traffic Rules!',
      );

      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Error inviting friends: $e');
      }
      return false;
    }
  }

  // Get shareable content for different types
  Map<String, String> getShareContent(ShareContentType type, {Map<String, dynamic>? data}) {
    switch (type) {
      case ShareContentType.app:
        return {
          'title': 'Check out $appName!',
          'message': '''
$appDescription

Download now: $appStoreUrl

#RwandaTraffic #DrivingSafety
          ''',
        };

      case ShareContentType.examScore:
        final score = data?['score'] ?? 0;
        final total = data?['total'] ?? 0;
        final passed = data?['passed'] ?? false;
        return {
          'title': 'My Traffic Rules Exam Score',
          'message': '''
Just scored $score/$total on my Rwanda Traffic Rules exam! ${passed ? '🎉' : '📚'}

Learning with $appName

Download: $appStoreUrl
          ''',
        };

      case ShareContentType.trafficTip:
        final tip = data?['tip'] ?? 'Stay safe on the roads!';
        return {
          'title': 'Traffic Safety Tip',
          'message': '''
🚦 $tip

Learn more with $appName: $appStoreUrl
          ''',
        };

      case ShareContentType.course:
        final courseName = data?['courseName'] ?? 'Traffic Rules Course';
        return {
          'title': 'Course Completed!',
          'message': '''
🎓 Just completed "$courseName"!

Building my traffic knowledge with $appName

Join me: $appStoreUrl
          ''',
        };

      default:
        return {
          'title': appName,
          'message': '$appDescription\n\n$appStoreUrl',
        };
    }
  }
}

enum ShareContentType {
  app,
  examScore,
  trafficTip,
  course,
  achievement,
}

class SocialPlatform {
  final String name;
  final String iconPath;
  final Function(String) shareFunction;

  SocialPlatform({
    required this.name,
    required this.iconPath,
    required this.shareFunction,
  });
}