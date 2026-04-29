import 'package:go_router/go_router.dart';
import 'app_routes.dart';

import '../features/main/ui/main_screen.dart';
import '../features/custom_voice/ui/custom_voice_screen.dart';
import '../features/settings/ui/settings_screen.dart';

final goRouter = GoRouter(
  initialLocation: AppRoutes.home.path,
  routes: [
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
