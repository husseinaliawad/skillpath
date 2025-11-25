import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:skillpath/theme.dart';
import 'package:skillpath/services/auth_service.dart';
import 'package:skillpath/services/application_service.dart';
import 'package:skillpath/services/test_service.dart';
import 'package:skillpath/services/question_bank_service.dart';
import 'package:skillpath/screens/landing_screen.dart';
import 'package:skillpath/screens/login_screen.dart';
import 'package:skillpath/screens/registration_screen.dart';
import 'package:skillpath/screens/contractor_dashboard.dart';
import 'package:skillpath/screens/trainer_dashboard.dart';
import 'package:skillpath/screens/exam_creator_dashboard.dart';

// Conditional imports for webview platform
import 'package:webview_flutter/webview_flutter.dart';
// Platform-specific imports
import 'package:webview_flutter_web/webview_flutter_web.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize WebView platform only on web
  if (kIsWeb) {
    try {
      WebViewPlatform.instance = WebWebViewPlatform();
    } catch (e) {
      print('WebView platform initialization failed: $e');
    }
  }
  // For mobile platforms, let the platform packages handle initialization automatically
  
  // Initialize services
  await AuthService().initialize();
  await ApplicationService().initialize(); // This will run the migration
  await QuestionBankService().initialize();
  await TestService().initialize();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SkillPath - Contractor Training & Certification',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.system,
      initialRoute: '/',
      routes: {
        '/': (context) => const LandingScreen(),
        '/login': (context) => const AuthWrapper(),
        '/registration': (context) => const RegistrationScreen(),
      },
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    
    if (authService.isLoggedIn) {
      if (authService.isTrainer) {
        return const TrainerDashboard();
      } else if (authService.isExamCreator) {
        return const ExamCreatorDashboard();
      } else {
        return const ContractorDashboard();
      }
    }
    
    return const LoginScreen();
  }
}
