import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/models/custom_voice.dart';
import '../../../services/injection.dart';
import '../../home/cubit/tts_cubit.dart';
import '../cubit/custom_voice_cubit.dart';

class CustomVoiceScreen extends StatelessWidget {
  const CustomVoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CustomVoiceCubit(sl(), sl()),
      child: const CustomVoiceView(),
    );
  }
}

class CustomVoiceView extends StatelessWidget {
  const CustomVoiceView({super.key});

  @override
  Widget build(BuildContext context) {
    final systemVoices = context.read<TtsCubit>().state.systemVoices;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Create Custom Voice',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20.sp),
        ),
      ),
      body: BlocBuilder<CustomVoiceCubit, CustomVoiceState>(
        builder: (context, state) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(vertical: 24.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    style: TextStyle(fontSize: 16.sp),
                    decoration: InputDecoration(
                      labelText: 'Voice Profile Name',
                      labelStyle: TextStyle(fontSize: 14.sp),
                      hintText: 'e.g. My Cool Narrator',
                      hintStyle: TextStyle(fontSize: 14.sp),
                      prefixIcon: Icon(Icons.badge_rounded, size: 22.sp),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      filled: true,
                      fillColor: Theme.of(context).cardColor,
                    ),
                    onChanged: (val) =>
                        context.read<CustomVoiceCubit>().setName(val),
                  ),
                  SizedBox(height: 32.h),

                  _SectionHeader(
                    title: 'Base System Voice',
                    icon: Icons.record_voice_over_rounded,
                  ),
                  SizedBox(height: 12.h),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outlineVariant
                            .withValues(alpha: 0.5),
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<CustomVoice>(
                        isExpanded: true,
                        value: state.baseVoice,
                        hint: Text(
                          'Select a base voice',
                          style: TextStyle(fontSize: 15.sp),
                        ),
                        borderRadius: BorderRadius.circular(20.r),
                        items: systemVoices.map((voice) {
                          return DropdownMenuItem(
                            value: voice,
                            child: Text(
                              voice.name,
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 15.sp,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (voice) {
                          if (voice != null) {
                            context.read<CustomVoiceCubit>().setBaseVoice(voice);
                            // Auto-play preview when base voice changes
                            context.read<CustomVoiceCubit>().previewVoice();
                          }
                        },
                      ),
                    ),
                  ),
                  SizedBox(height: 32.h),

                  _SectionHeader(
                    title: 'Pitch Settings',
                    icon: Icons.height_rounded,
                    value: state.pitch.toStringAsFixed(1),
                  ),
                  Slider(
                    value: state.pitch,
                    min: 0.5,
                    max: 2.0,
                    divisions: 15,
                    activeColor: primaryColor,
                    onChanged: (val) =>
                        context.read<CustomVoiceCubit>().setPitch(val),
                    onChangeEnd: (val) {
                      // Auto-play preview when user stops sliding
                      context.read<CustomVoiceCubit>().previewVoice();
                    },
                  ),
                  SizedBox(height: 24.h),

                  _SectionHeader(
                    title: 'Speech Rate (Speed)',
                    icon: Icons.speed_rounded,
                    value: state.rate.toStringAsFixed(1),
                  ),
                  Slider(
                    value: state.rate,
                    min: 0.1,
                    max: 1.0,
                    divisions: 9,
                    activeColor: primaryColor,
                    onChanged: (val) =>
                        context.read<CustomVoiceCubit>().setRate(val),
                    onChangeEnd: (val) {
                      // Auto-play preview when user stops sliding
                      context.read<CustomVoiceCubit>().previewVoice();
                    },
                  ),
                  SizedBox(height: 48.h),

                  ElevatedButton(
                    onPressed: state.name.isEmpty || state.baseVoice == null
                        ? null
                        : () async {
                            await context.read<CustomVoiceCubit>().saveVoice();
                            if (context.mounted) {
                              context.read<TtsCubit>().loadCustomVoices();
                              Navigator.pop(context);
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.all(18.r),
                      elevation: 0,
                      backgroundColor: primaryColor,
                      foregroundColor: Theme.of(context).colorScheme.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24.r),
                      ),
                    ),
                    child: Text(
                      'Save Custom Voice',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16.sp,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final String? value;

  const _SectionHeader({required this.title, required this.icon, this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18.sp, color: Colors.grey.shade600),
        SizedBox(width: 8.w),
        Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14.sp,
            color: Colors.grey.shade700,
          ),
        ),
        if (value != null) ...[
          const Spacer(),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(
                alpha: 0.1,
              ),
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: Text(
              value!,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12.sp,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
