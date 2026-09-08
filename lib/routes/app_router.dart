import 'package:go_router/go_router.dart';
import 'app_routes.dart';

import '../features/onboarding/ui/onboarding_screen.dart';
import '../features/main/ui/main_screen.dart';
import '../features/custom_voice/ui/custom_voice_screen.dart';
import '../features/settings/ui/settings_screen.dart';
import '../services/injection.dart';
import '../services/storage_service.dart';

final goRouter = GoRouter(
  initialLocation: sl<StorageService>().hasCompletedOnboarding()
      ? AppRoutes.home.path
      : AppRoutes.onboarding.path,
  routes: [
    GoRoute(
      name: AppRoutes.onboarding.name,
      path: AppRoutes.onboarding.path,
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      name: AppRoutes.home.name,
      path: AppRoutes.home.path,
      builder: (context, state) => const MainScreen(),
    ),
    GoRoute(
      name: AppRoutes.customVoice.name,
      path: AppRoutes.customVoice.path,
      builder: (context, state) => const CustomVoiceScreen(),
    ),
    GoRoute(
      name: AppRoutes.settings.name,
      path: AppRoutes.settings.path,
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
);
