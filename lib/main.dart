import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:true_voice/navigation/app_route_transitions.dart';
import 'package:true_voice/screens/feedback_screen.dart';
import 'package:true_voice/screens/home_screen.dart';
import 'package:true_voice/screens/loading_screen.dart';
import 'package:true_voice/screens/onboarding_screen.dart';
import 'package:true_voice/screens/profile_screen.dart';
import 'package:true_voice/screens/progress_screen.dart';
import 'package:true_voice/screens/splash_screen.dart';
import 'package:true_voice/screens/task_screen.dart';
import 'package:true_voice/screens/word_detail_screen.dart';
import 'package:true_voice/services/app_repository.dart';
import 'package:true_voice/services/notification_scheduler_service.dart';
import 'package:true_voice/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppRepository.instance.initialize();
  await NotificationSchedulerService.instance.initialize();
  await NotificationSchedulerService.instance.requestPermissions();
  runApp(TrueVoiceApp(initialRoute: _resolveInitialRoute()));
}

String _resolveInitialRoute() {
  return '/splash';
}

class TrueVoiceApp extends StatelessWidget {
  const TrueVoiceApp({super.key, required this.initialRoute});

  final String initialRoute;

  Widget _screenForRoute(RouteSettings settings) {
    final routeName = settings.name;
    switch (routeName) {
      case '/splash':
        return const SplashScreen();
      case '/':
      case '/onboarding':
        return const OnboardingScreen();
      case LoadingScreen.route:
        return const LoadingScreen();
      case HomeScreen.route:
        return const HomeScreen();
      case WordDetailScreen.route:
        return WordDetailScreen(word: settings.arguments as String?);
      case TaskScreen.route:
        return const TaskScreen();
      case FeedbackScreen.route:
        return const FeedbackScreen();
      case ProgressScreen.route:
        return const ProgressScreen();
      case ProfileScreen.route:
        return const ProfileScreen();
      default:
        return const OnboardingScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp(
        title: 'True Voice',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark(),
        initialRoute: initialRoute,
        onGenerateRoute: (settings) {
          final child = _screenForRoute(settings);
          return AppRouteTransitions.buildRoute(
            settings: settings,
            child: child,
          );
        },
      ),
    );
  }
}
