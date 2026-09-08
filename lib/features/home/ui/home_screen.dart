import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:narrify/core/utils/app_images.dart';

import '../../../routes/app_routes.dart';
import '../../../core/utils/my_toast.dart';
import '../cubit/tts_cubit.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _showVoiceSelector(BuildContext context) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalCtx) {
        return BlocBuilder<TtsCubit, TtsState>(
          builder: (context, state) {
            final allVoices = [...state.customVoices, ...state.systemVoices];
            return DraggableScrollableSheet(
              initialChildSize: 0.8,
              minChildSize: 0.5,
              maxChildSize: 0.95,
              builder: (_, controller) {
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
                      Text(
                        'Select Voice Profile',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5,
                          fontSize: 20.sp,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Expanded(
                        child: ListView.separated(
                          controller: controller,
                          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 32.h),
                          itemCount: allVoices.length + 1,
                          separatorBuilder: (context, index) =>
                              SizedBox(height: 8.h),
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return ListTile(
                                leading: Container(
                                  padding: EdgeInsets.all(8.r),
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.primary.withValues(
                                      alpha: 0.1,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.add_rounded,
                                    color: theme.colorScheme.primary,
                                    size: 24.sp,
                                  ),
                                ),
                                title: Text(
                                  'Create Custom Voice',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16.sp,
                                  ),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                                onTap: () {
                                  Navigator.pop(modalCtx);
                                  context
                                      .pushScreenName(AppRoutes.customVoice)
                                      .then((_) {
                                        if (context.mounted) {
                                          context
                                              .read<TtsCubit>()
                                              .loadCustomVoices();
                                        }
                                      });
                                },
                              );
                            }

                            final voice = allVoices[index - 1];
                            final isCustom = !voice.id.startsWith('system_');
                            final isSelected =
                                state.selectedVoice?.id == voice.id;
                            final isPreviewing =
                                state.previewingVoiceId == voice.id;

                            return Container(
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? theme.colorScheme.primary.withValues(
                                        alpha: 0.05,
                                      )
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(20.r),
                                border: Border.all(
                                  color: isSelected
                                      ? theme.colorScheme.primary.withValues(
                                          alpha: 0.3,
                                        )
                                      : Colors.transparent,
                                ),
                              ),
                              child: ListTile(
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 4.h,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20.r),
                                ),
                                selected: isSelected,
                                title: Text(
                                  voice.name,
                                  style: TextStyle(
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.w600,
                                    fontSize: 16.sp,
                                    color: isSelected
                                        ? theme.colorScheme.primary
                                        : null,
                                  ),
                                ),
                                subtitle: Text(
                                  '${voice.locale ?? "Default"} ${isCustom ? "• Custom Profile" : ""}',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: isSelected
                                        ? theme.colorScheme.primary.withValues(
                                            alpha: 0.7,
                                          )
                                        : Colors.grey.shade600,
                                  ),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (isCustom)
                                      IconButton(
                                        icon: Icon(
                                          Icons.delete_outline_rounded,
                                          color: Colors.redAccent,
                                          size: 20.sp,
                                        ),
                                        onPressed: () =>
                                            _showDeleteVoiceBottomSheet(
                                              context,
                                              voice.id,
                                            ),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                    IconButton(
                                      icon: Icon(
                                        isPreviewing
                                            ? Icons.stop_circle_rounded
                                            : Icons.play_circle_outline,
                                        size: 24.sp,
                                      ),
                                      color: isPreviewing
                                          ? theme.colorScheme.primary
                                          : (isSelected
                                                ? theme.colorScheme.primary
                                                : null),
                                      onPressed: () {
                                        context.read<TtsCubit>().previewVoice(
                                          voice,
                                        );
                                      },
                                    ),
                                  ],
                                ),
                                onTap: () async {
                                  await context.read<TtsCubit>().selectVoice(
                                    voice,
                                  );
                                  if (context.mounted) {
                                    Navigator.pop(modalCtx);
                                  }
                                },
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
    ).then((_) {
      if (context.mounted) {
        context.read<TtsCubit>().stop();
      }
    });
  }

  void _showDeleteVoiceBottomSheet(BuildContext context, String voiceId) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.all(24.r),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
            SizedBox(height: 24.h),
            Text(
              'Delete Voice Profile',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 20.sp,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            Text(
              'Are you sure you want to delete this custom voice profile? This action cannot be undone.',
              style: TextStyle(color: Colors.grey, fontSize: 15.sp),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32.h),
            ElevatedButton(
              onPressed: () {
                context.read<TtsCubit>().deleteCustomVoice(voiceId);
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                padding: EdgeInsets.all(16.r),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
              child: Text(
                'Delete',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp),
              ),
            ),
            SizedBox(height: 12.h),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              style: TextButton.styleFrom(padding: EdgeInsets.all(16.r)),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.bold,
                  fontSize: 15.sp,
                ),
              ),
            ),
            SizedBox(height: 16.h),
          ],
        ),
      ),
    );
  }

  void _showDownloadBottomSheet(BuildContext context) {
    final TextEditingController filenameController = TextEditingController(
      text: 'Audio_${DateTime.now().millisecondsSinceEpoch}',
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        final theme = Theme.of(context);
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom,
          ),
          child: Container(
            padding: EdgeInsets.all(24.r),
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
                SizedBox(height: 24.h),
                Text(
                  'Save Audio File',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                    fontSize: 20.sp,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 24.h),
                TextField(
                  controller: filenameController,
                  style: TextStyle(fontSize: 16.sp),
                  decoration: InputDecoration(
                    labelText: 'File Name',
                    labelStyle: TextStyle(fontSize: 14.sp),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    filled: true,
                    fillColor: theme.cardColor,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 16.h,
                    ),
                  ),
                ),
                SizedBox(height: 32.h),
                ElevatedButton.icon(
                  onPressed: () {
                    final name = filenameController.text.trim();
                    Navigator.pop(sheetCtx);
                    context.read<TtsCubit>().download(name);
                  },
                  icon: Icon(Icons.download_rounded, size: 20.sp),
                  label: Text(
                    'Download',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.all(20.r),
                    elevation: 0,
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24.r),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      ),
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Image.asset(AppImages.appLogo, width: 38.w, height: 38.h),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  'Narrify',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 20.sp,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.settings_rounded, size: 24.sp),
              tooltip: 'Settings',
              onPressed: () => context.pushScreenName(AppRoutes.settings),
            ),
            SizedBox(width: 8.w),
          ],
        ),
        body: BlocConsumer<TtsCubit, TtsState>(
          listener: (context, state) {
            if (state.status == TtsStatus.error) {
              MyToast.error(state.errorMessage ?? 'An error occurred');
              context.read<TtsCubit>().resetStatus();
            } else if (state.status == TtsStatus.success &&
                state.audioPath != null) {
              MyToast.success('Audio saved successfully!');
              context.read<TtsCubit>().resetStatus();
            }
          },
          builder: (context, state) {
            if (state.status == TtsStatus.loading &&
                state.systemVoices.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 240.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24.r),
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant.withValues(
                          alpha: 0.5,
                        ),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 16.r,
                          offset: Offset(0, 4.h),
                        ),
                      ],
                    ),
                    child: TextField(
                      maxLines: null,
                      expands: true,
                      textAlignVertical: TextAlignVertical.top,
                      style: TextStyle(fontSize: 16.sp),
                      decoration: InputDecoration(
                        hintText: 'Type or paste text here to convert it into speech...',
                        hintStyle: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 15.sp,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24.r),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: theme.cardColor,
                        contentPadding: REdgeInsets.all(16),
                      ),
                      onChanged: (text) =>
                          context.read<TtsCubit>().setText(text),
                    ),
                  ),
                  SizedBox(height: 32.h),
                  Text(
                    'Selected Voice',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 16.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  InkWell(
                    onTap: () => _showVoiceSelector(context),
                    borderRadius: BorderRadius.circular(20.r),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20.w,
                        vertical: 16.h,
                      ),
                      decoration: BoxDecoration(
                        color: theme.cardColor,
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: theme.colorScheme.outlineVariant.withValues(
                            alpha: 0.5,
                          ),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 10.r,
                            offset: Offset(0, 2.h),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              state.selectedVoice?.name ?? 'Choose a voice',
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 16.sp,
                              ),
                            ),
                          ),
                          Icon(Icons.keyboard_arrow_down_rounded, size: 24.sp),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 28.h),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed:
                              state.text.isEmpty ||
                                  state.status == TtsStatus.loading
                              ? null
                              : () {
                                  if (state.isPlaying) {
                                    context.read<TtsCubit>().stop();
                                  } else {
                                    context.read<TtsCubit>().play();
                                  }
                                },
                          icon: Icon(
                            state.isPlaying
                                ? Icons.stop_circle_rounded
                                : Icons.play_circle_fill_rounded,
                            size: 24.sp,
                          ),
                          label: Text(
                            state.isPlaying ? 'Stop' : 'Play',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: REdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 16,
                            ),
                            elevation: 0,
                            backgroundColor: theme.colorScheme.primary,
                            foregroundColor: theme.colorScheme.onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        flex: 1,
                        child: ElevatedButton.icon(
                          onPressed:
                              state.text.isEmpty ||
                                  state.status == TtsStatus.loading ||
                                  state.isPlaying
                              ? null
                              : () => _showDownloadBottomSheet(context),
                          icon:
                              state.status == TtsStatus.loading &&
                                  !state.isPlaying
                              ? SizedBox(
                                  height: 20.r,
                                  width: 20.r,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : Icon(Icons.download_rounded, size: 20.sp),
                          label: Text(
                            'Save',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: REdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 16,
                            ),
                            elevation: 0,
                            backgroundColor: theme.colorScheme.primaryContainer,
                            foregroundColor:
                                theme.colorScheme.onPrimaryContainer,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 32.h),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
