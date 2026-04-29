part of 'custom_voice_cubit.dart';

class CustomVoiceState extends Equatable {
  final String name;
  final double pitch;
  final double rate;
  final CustomVoice? baseVoice;
  final bool isPreviewing;
  
  const CustomVoiceState({
    this.name = '',
    this.pitch = 1.0,
    this.rate = 0.5,
    this.baseVoice,
    this.isPreviewing = false,
  });

  CustomVoiceState copyWith({
    String? name,
    double? pitch,
    double? rate,
    CustomVoice? baseVoice,
    bool? isPreviewing,
  }) {
    return CustomVoiceState(
      name: name ?? this.name,
      pitch: pitch ?? this.pitch,
      rate: rate ?? this.rate,
      baseVoice: baseVoice ?? this.baseVoice,
      isPreviewing: isPreviewing ?? this.isPreviewing,
    );
  }

  @override
  List<Object?> get props => [name, pitch, rate, baseVoice, isPreviewing];
}
