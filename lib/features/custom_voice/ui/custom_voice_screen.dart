import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/models/custom_voice.dart';
import '../../../core/utils/my_toast.dart';
import '../../../services/injection.dart';
import '../../home/cubit/tts_cubit.dart';
import '../cubit/custom_voice_cubit.dart';

class CustomVoiceScreen extends StatelessWidget {
  const CustomVoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ttsState = context.read<TtsCubit>().state;
    final initialVoice = ttsState.selectedVoice ??
        (ttsState.systemVoices.isNotEmpty ? ttsState.systemVoices.first : null);

    return BlocProvider(
      create: (context) => CustomVoiceCubit(
        sl(),
        sl(),
        initialBaseVoice: initialVoice,
      ),
      child: const CustomVoiceView(),
    );
  }
}

class CustomVoiceView extends StatefulWidget {
  const CustomVoiceView({super.key});

  @override
  State<CustomVoiceView> createState() => _CustomVoiceViewState();
}

class _CustomVoiceViewState extends State<CustomVoiceView> {
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _openBaseVoicePicker(
    BuildContext context,
    List<CustomVoice> systemVoices,
    CustomVoice? currentVoice,
  ) {
    if (systemVoices.isEmpty) {
      context.read<TtsCubit>().reloadVoices();
      MyToast.info('Refreshing available system voices...');
      return;
    }

    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        String searchQuery = '';
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final filteredVoices = systemVoices.where((voice) {
              if (searchQuery.trim().isEmpty) return true;
              final query = searchQuery.toLowerCase();
              final matchesName = voice.name.toLowerCase().contains(query);
              final matchesLocale =
                  (voice.locale ?? '').toLowerCase().contains(query);
              return matchesName || matchesLocale;
            }).toList();

            return DraggableScrollableSheet(
              initialChildSize: 0.75,
              minChildSize: 0.4,
              maxChildSize: 0.95,
              builder: (_, scrollController) {
                return Container(
                  decoration: BoxDecoration(
                    color: theme.scaffoldBackgroundColor,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(28.r),
                    ),
                  ),
                  child: Column(
                    children: [
                      SizedBox(height: 12.h),
                      Center(
                        child: Container(
                          width: 40.w,
                          height: 4.h,
                          decoration: BoxDecoration(
                            color: Colors.grey.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(2.r),
                          ),
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Row(
                          children: [
                            Text(
                              'Select Base Voice',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 18.sp,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.w,
                                vertical: 4.h,
                              ),
                              decoration: BoxDecoration(
                                color: primaryColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Text(
                                '${systemVoices.length} voices',
                                style: TextStyle(
                                  color: primaryColor,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12.sp,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: TextField(
                          style: TextStyle(fontSize: 14.sp),
                          decoration: InputDecoration(
                            hintText: 'Search voice or language code...',
                            prefixIcon: Icon(Icons.search_rounded, size: 20.sp),
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 12.h,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                            filled: true,
                            fillColor: theme.cardColor,
                          ),
                          onChanged: (val) {
                            setSheetState(() {
                              searchQuery = val;
                            });
                          },
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Expanded(
                        child: filteredVoices.isEmpty
                            ? Center(
                                child: Text(
                                  'No voices matching "$searchQuery"',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              )
                            : ListView.separated(
                                controller: scrollController,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 12.h,
                                ),
                                itemCount: filteredVoices.length,
                                separatorBuilder: (_, _) =>
                                    SizedBox(height: 8.h),
                                itemBuilder: (itemCtx, index) {
                                  final voice = filteredVoices[index];
                                  final isSelected =
                                      currentVoice?.id == voice.id;

                                  return Material(
                                    color: isSelected
                                        ? primaryColor.withValues(alpha: 0.08)
                                        : theme.cardColor,
                                    borderRadius: BorderRadius.circular(16.r),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(16.r),
                                      onTap: () {
                                        context
                                            .read<CustomVoiceCubit>()
                                            .setBaseVoice(voice);
                                        context
                                            .read<CustomVoiceCubit>()
                                            .previewVoice();
                                        Navigator.pop(sheetContext);
                                      },
                                      child: Container(
                                        constraints:
                                            BoxConstraints(minHeight: 52.h),
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 16.w,
                                          vertical: 10.h,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(16.r),
                                          border: Border.all(
                                            color: isSelected
                                                ? primaryColor.withValues(
                                                    alpha: 0.4,
                                                  )
                                                : theme.colorScheme
                                                    .outlineVariant
                                                    .withValues(alpha: 0.3),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              isSelected
                                                  ? Icons
                                                      .radio_button_checked_rounded
                                                  : Icons
                                                      .radio_button_off_rounded,
                                              color: isSelected
                                                  ? primaryColor
                                                  : Colors.grey.shade400,
                                              size: 20.sp,
                                            ),
                                            SizedBox(width: 12.w),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    voice.name,
                                                    style: TextStyle(
                                                      fontWeight: isSelected
                                                          ? FontWeight.bold
                                                          : FontWeight.w500,
                                                      fontSize: 14.sp,
                                                    ),
                                                  ),
                                                  if (voice.locale != null &&
                                                      voice
                                                          .locale!.isNotEmpty) ...[
                                                    SizedBox(height: 2.h),
                                                    Text(
                                                      voice.locale!,
                                                      style: TextStyle(
                                                        fontSize: 12.sp,
                                                        color: Colors
                                                            .grey.shade600,
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                            IconButton(
                                              icon: Icon(
                                                Icons.volume_up_rounded,
                                                size: 20.sp,
                                                color: primaryColor,
                                              ),
                                              tooltip: 'Preview Voice',
                                              constraints: const BoxConstraints(
                                                minWidth: 48,
                                                minHeight: 48,
                                              ),
                                              onPressed: () {
                                                context
                                                    .read<CustomVoiceCubit>()
                                                    .setBaseVoice(voice);
                                                context
                                                    .read<CustomVoiceCubit>()
                                                    .previewVoice();
                                              },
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
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Create Custom Voice',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20.sp),
        ),
      ),
      body: BlocBuilder<TtsCubit, TtsState>(
        builder: (context, ttsState) {
          return BlocBuilder<CustomVoiceCubit, CustomVoiceState>(
            builder: (context, state) {
              final systemVoices = ttsState.systemVoices;

              // If baseVoice not yet selected, assign the first available
              if (state.baseVoice == null && systemVoices.isNotEmpty) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (context.mounted && state.baseVoice == null) {
                    context
                        .read<CustomVoiceCubit>()
                        .setBaseVoice(systemVoices.first);
                  }
                });
              }

              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(vertical: 24.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _nameController,
                        style: TextStyle(fontSize: 16.sp),
                        decoration: InputDecoration(
                          labelText: 'Voice Profile Name',
                          labelStyle: TextStyle(fontSize: 14.sp),
                          hintText: 'e.g. Nova, Atlas, or Echo',
                          hintStyle: TextStyle(fontSize: 14.sp),
                          prefixIcon: Icon(Icons.badge_rounded, size: 22.sp),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          filled: true,
                          fillColor: theme.cardColor,
                        ),
                        onChanged: (val) =>
                            context.read<CustomVoiceCubit>().setName(val),
                      ),
                      SizedBox(height: 28.h),

                      _SectionHeader(
                        title: 'Base System Voice',
                        icon: Icons.record_voice_over_rounded,
                        value: state.baseVoice?.locale,
                      ),
                      SizedBox(height: 12.h),

                      // Amazon touch target compliant interactive button (>= 48x48 dp)
                      Material(
                        color: theme.cardColor,
                        borderRadius: BorderRadius.circular(20.r),
                        child: InkWell(
                          onTap: () => _openBaseVoicePicker(
                            context,
                            systemVoices,
                            state.baseVoice,
                          ),
                          borderRadius: BorderRadius.circular(20.r),
                          child: Container(
                            constraints: BoxConstraints(minHeight: 56.h),
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 14.h,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20.r),
                              border: Border.all(
                                color: theme.colorScheme.outlineVariant
                                    .withValues(alpha: 0.5),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(8.r),
                                  decoration: BoxDecoration(
                                    color: primaryColor.withValues(alpha: 0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.record_voice_over_rounded,
                                    size: 20.sp,
                                    color: primaryColor,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        state.baseVoice?.name ??
                                            (systemVoices.isEmpty
                                                ? 'Loading voices (tap to refresh)...'
                                                : 'Select a base voice'),
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 15.sp,
                                          color: state.baseVoice != null
                                              ? theme.textTheme.bodyLarge?.color
                                              : theme.hintColor,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      if (state.baseVoice?.locale != null &&
                                          state
                                              .baseVoice!.locale!.isNotEmpty) ...[
                                        SizedBox(height: 2.h),
                                        Text(
                                          'Locale: ${state.baseVoice!.locale!}',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Container(
                                  padding: EdgeInsets.all(6.r),
                                  decoration: BoxDecoration(
                                    color: primaryColor.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(10.r),
                                  ),
                                  child: Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 20.sp,
                                    color: primaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 28.h),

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
                          context.read<CustomVoiceCubit>().previewVoice();
                        },
                      ),
                      SizedBox(height: 24.h),

                      // Voice Preview Button
                      OutlinedButton.icon(
                        onPressed: state.baseVoice == null || state.isPreviewing
                            ? null
                            : () =>
                                context.read<CustomVoiceCubit>().previewVoice(),
                        style: OutlinedButton.styleFrom(
                          minimumSize: Size.fromHeight(50.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          side: BorderSide(
                            color: primaryColor.withValues(alpha: 0.5),
                          ),
                        ),
                        icon: state.isPreviewing
                            ? SizedBox(
                                width: 18.sp,
                                height: 18.sp,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: primaryColor,
                                ),
                              )
                            : Icon(
                                Icons.play_circle_outline_rounded,
                                size: 22.sp,
                                color: primaryColor,
                              ),
                        label: Text(
                          state.isPreviewing
                              ? 'Playing Preview...'
                              : 'Test Voice Preview',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15.sp,
                            color: primaryColor,
                          ),
                        ),
                      ),
                      SizedBox(height: 32.h),

                      ElevatedButton(
                        onPressed: () async {
                          final cubit = context.read<CustomVoiceCubit>();
                          final name = cubit.state.name.trim();
                          final baseVoice = cubit.state.baseVoice;

                          if (name.isEmpty) {
                            MyToast.warning('Please enter a voice profile name');
                            return;
                          }
                          if (baseVoice == null) {
                            MyToast.warning('Please select a base system voice');
                            return;
                          }

                          await cubit.saveVoice();
                          if (context.mounted) {
                            context.read<TtsCubit>().loadCustomVoices();
                            MyToast.success('Custom voice saved successfully!');
                            Navigator.pop(context);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          minimumSize: Size.fromHeight(56.h),
                          elevation: 0,
                          backgroundColor: primaryColor,
                          foregroundColor:
                              Theme.of(context).colorScheme.onPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.r),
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
        if (value != null && value!.isNotEmpty) ...[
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
