import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
        title: const Text('Create Custom Voice', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: BlocBuilder<CustomVoiceCubit, CustomVoiceState>(
        builder: (context, state) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    decoration: InputDecoration(
                      labelText: 'Voice Profile Name',
                      hintText: 'e.g. My Cool Narrator',
                      prefixIcon: const Icon(Icons.badge_rounded),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      filled: true,
                      fillColor: Theme.of(context).cardColor,
                    ),
                    onChanged: (val) => context.read<CustomVoiceCubit>().setName(val),
                  ),
                  const SizedBox(height: 32),
                  
                  _SectionHeader(title: 'Base System Voice', icon: Icons.record_voice_over_rounded),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5)),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<CustomVoice>(
                        isExpanded: true,
                        value: state.baseVoice,
                        hint: const Text('Select a base voice'),
                        borderRadius: BorderRadius.circular(20),
                        items: systemVoices.map((voice) {
                          return DropdownMenuItem(
                            value: voice,
                            child: Text(voice.name, style: const TextStyle(fontWeight: FontWeight.w500)),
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
                  const SizedBox(height: 32),
                  
                  _SectionHeader(title: 'Pitch Settings', icon: Icons.height_rounded, value: state.pitch.toStringAsFixed(1)),
                  Slider(
                    value: state.pitch,
                    min: 0.5,
                    max: 2.0,
                    divisions: 15,
                    activeColor: primaryColor,
                    onChanged: (val) => context.read<CustomVoiceCubit>().setPitch(val),
                    onChangeEnd: (val) {
                      // Auto-play preview when user stops sliding
                      context.read<CustomVoiceCubit>().previewVoice();
                    },
                  ),
                  const SizedBox(height: 24),
                  
                  _SectionHeader(title: 'Speech Rate (Speed)', icon: Icons.speed_rounded, value: state.rate.toStringAsFixed(1)),
                  Slider(
                    value: state.rate,
                    min: 0.1,
                    max: 1.0,
                    divisions: 9,
                    activeColor: primaryColor,
                    onChanged: (val) => context.read<CustomVoiceCubit>().setRate(val),
                    onChangeEnd: (val) {
                      // Auto-play preview when user stops sliding
                      context.read<CustomVoiceCubit>().previewVoice();
                    },
                  ),
                  const SizedBox(height: 48),
                  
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
                      padding: const EdgeInsets.all(18),
                      elevation: 0,
                      backgroundColor: primaryColor,
                      foregroundColor: Theme.of(context).colorScheme.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    child: const Text('Save Custom Voice', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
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
        Icon(icon, size: 18, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: Colors.grey.shade700,
          ),
        ),
        if (value != null) ...[
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              value!,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
