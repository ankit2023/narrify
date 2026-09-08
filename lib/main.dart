import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:toastification/toastification.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'routes/app_router.dart';
import 'services/injection.dart';
import 'features/home/cubit/tts_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();
  await initInjection();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => TtsCubit(sl(), sl())..init()),
        BlocProvider(create: (context) => ThemeCubit(sl())),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          return ScreenUtilInit(
            designSize: const Size(390, 844),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (context, child) {
              return ToastificationWrapper(
                child: MaterialApp.router(
                  title: 'Narrify',
                  theme: AppTheme.lightTheme(themeState.primaryColor),
                  darkTheme: AppTheme.darkTheme(themeState.primaryColor),
                  themeMode: themeState.themeMode,
                  routerConfig: goRouter,
                  debugShowCheckedModeBanner: false,
                ),
              );
            },
          );
        },
      ),
    );
  }
}

