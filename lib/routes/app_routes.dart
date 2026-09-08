import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

enum AppRoutes {
  onboarding(name: 'onboarding', path: '/onboarding'),
  home(name: 'home', path: '/'),
  customVoice(name: 'customVoice', path: '/custom-voice'),
  settings(name: 'settings', path: '/settings');

  final String name;
  final String path;

  const AppRoutes({
    required this.name,
    required this.path,
  });
}

extension AppRoutesExtension on BuildContext {
  void goToScreenName(AppRoutes route, {Object? extra}) {
    goNamed(route.name, extra: extra);
  }

  Future<T?> pushScreenName<T>(AppRoutes route, {Object? extra}) {
    return pushNamed<T>(route.name, extra: extra);
  }

  void popScreen() {
    if (canPop()) {
      pop();
    }
  }
}
