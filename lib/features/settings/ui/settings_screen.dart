import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/theme_cubit.dart';
import '../../../core/widgets/ad_banner_widget.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = [
      Colors.deepPurpleAccent,
      Colors.indigoAccent,
      Colors.blueAccent,
      Colors.teal,
      Colors.green,
      Colors.orange,
      Colors.redAccent,
      Colors.pinkAccent,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20.sp),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: BlocBuilder<ThemeCubit, ThemeState>(
              builder: (context, state) {
                return ListView(
                  padding: EdgeInsets.all(24.r),
                  children: [
                    Text(
                      'Theme Mode',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    SegmentedButton<ThemeMode>(
                      segments: [
                        ButtonSegment(
                          value: ThemeMode.system,
                          label: Text(
                            'System',
                            style: TextStyle(fontSize: 13.sp),
                          ),
                          icon: Icon(Icons.brightness_auto, size: 18.sp),
                        ),
                        ButtonSegment(
                          value: ThemeMode.light,
                          label: Text(
                            'Light',
                            style: TextStyle(fontSize: 13.sp),
                          ),
                          icon: Icon(Icons.light_mode, size: 18.sp),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          label: Text(
                            'Dark',
                            style: TextStyle(fontSize: 13.sp),
                          ),
                          icon: Icon(Icons.dark_mode, size: 18.sp),
                        ),
                      ],
                      selected: {state.themeMode},
                      onSelectionChanged: (Set<ThemeMode> newSelection) {
                        context.read<ThemeCubit>().updateTheme(
                          newSelection.first,
                        );
                      },
                    ),
                    SizedBox(height: 48.h),

                    Text(
                      'Primary Color',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Wrap(
                      spacing: 16.w,
                      runSpacing: 16.h,
                      children: colors.map((color) {
                        final isSelected =
                            state.primaryColor.toARGB32() == color.toARGB32();
                        return GestureDetector(
                          onTap: () =>
                              context.read<ThemeCubit>().updateColor(color),
                          child: Container(
                            width: 56.w,
                            height: 56.w,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: isSelected
                                  ? Border.all(color: Colors.white, width: 3.w)
                                  : null,
                            ),
                            child: isSelected
                                ? Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 24.sp,
                                  )
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                );
              },
            ),
          ),
          // Banner ad for Settings Screen
          Container(
            color: Theme.of(context).cardColor,
            child: const SafeArea(top: false, child: AdBannerWidget()),
          ),
        ],
      ),
    );
  }
}
