part of 'tts_cubit.dart';

enum TtsStatus { initial, loading, success, error }

class TtsState extends Equatable {
  final TtsStatus status;
  final String text;
  final List<CustomVoice> systemVoices;
  final List<CustomVoice> customVoices;
  final CustomVoice? selectedVoice;
  final String? audioPath;
  final String? errorMessage;
  final bool isPlaying;
  final String? previewingVoiceId;
  final String? playingHistoryItemId;
  final List<HistoryItem> history;

  const TtsState({
    this.status = TtsStatus.initial,
    this.text = '',
    this.systemVoices = const [],
    this.customVoices = const [],
    this.selectedVoice,
    this.audioPath,
    this.errorMessage,
    this.isPlaying = false,
    this.previewingVoiceId,
    this.playingHistoryItemId,
    this.history = const [],
  });

  TtsState copyWith({
    TtsStatus? status,
    String? text,
    List<CustomVoice>? systemVoices,
    List<CustomVoice>? customVoices,
    CustomVoice? selectedVoice,
    String? audioPath,
    String? errorMessage,
    bool? isPlaying,
    String? previewingVoiceId,
    bool clearPreviewingVoiceId = false,
    String? playingHistoryItemId,
    bool clearPlayingHistoryItemId = false,
    List<HistoryItem>? history,
  }) {
    return TtsState(
      status: status ?? this.status,
      text: text ?? this.text,
      systemVoices: systemVoices ?? this.systemVoices,
      customVoices: customVoices ?? this.customVoices,
      selectedVoice: selectedVoice ?? this.selectedVoice,
      audioPath: audioPath ?? this.audioPath,
      errorMessage: errorMessage ?? this.errorMessage,
      isPlaying: isPlaying ?? this.isPlaying,
      previewingVoiceId: clearPreviewingVoiceId ? null : (previewingVoiceId ?? this.previewingVoiceId),
      playingHistoryItemId: clearPlayingHistoryItemId ? null : (playingHistoryItemId ?? this.playingHistoryItemId),
      history: history ?? this.history,
    );
  }

  @override
  List<Object?> get props => [
        status,
        text,
        systemVoices,
        customVoices,
        selectedVoice,
        audioPath,
        errorMessage,
        isPlaying,
        previewingVoiceId,
        playingHistoryItemId,
        history,
      ];
}
