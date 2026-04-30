import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../core/models/custom_voice.dart';
import '../../../core/models/history_item.dart';
import '../../../services/storage_service.dart';
import '../../../services/tts_service.dart';

part 'tts_state.dart';

class TtsCubit extends Cubit<TtsState> {
  final TtsService _ttsService;
  final StorageService _storageService;

  TtsCubit(this._ttsService, this._storageService) : super(const TtsState());

  Future<void> init() async {
    emit(state.copyWith(status: TtsStatus.loading));
    try {
      final rawVoices = await _ttsService.getVoices();
      final systemVoices = rawVoices.map((v) {
        return CustomVoice(
          id: 'system_${v['name']}',
          name: v['name'] ?? 'Default Voice',
          pitch: 1.0,
          rate: 0.5,
          locale: v['locale'],
          voiceName: v['name'],
        );
      }).toList();
      
      final customVoices = _storageService.getCustomVoices();
      final history = await _storageService.getHistory();
      
      emit(state.copyWith(
        status: TtsStatus.initial,
        systemVoices: systemVoices,
        customVoices: customVoices,
        history: history,
        selectedVoice: systemVoices.isNotEmpty ? systemVoices.first : null,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: TtsStatus.error,
        errorMessage: 'Failed to load voices: $e',
      ));
    }
  }

  void loadCustomVoices() {
    final customVoices = _storageService.getCustomVoices();
    emit(state.copyWith(customVoices: customVoices));
  }

  Future<void> deleteCustomVoice(String id) async {
    await _storageService.deleteCustomVoice(id);
    final customVoices = _storageService.getCustomVoices();
    
    // If the deleted voice was selected, reset to first system voice
    CustomVoice? newSelected = state.selectedVoice;
    if (state.selectedVoice?.id == id) {
      newSelected = state.systemVoices.isNotEmpty ? state.systemVoices.first : null;
    }
    
    emit(state.copyWith(
      customVoices: customVoices,
      selectedVoice: newSelected,
    ));
  }

  void setText(String text) {
    emit(state.copyWith(text: text));
  }

  Future<void> selectVoice(CustomVoice voice) async {
    await _ttsService.stop();
    emit(state.copyWith(selectedVoice: voice, clearPreviewingVoiceId: true));
  }

  void resetStatus() {
    emit(state.copyWith(status: TtsStatus.initial, errorMessage: null, audioPath: null));
  }

  Future<void> play() async {
    if (state.text.isEmpty || state.selectedVoice == null) return;
    
    await _ttsService.stop();
    // A small delay to ensure TTS engine is ready for new command
    await Future.delayed(const Duration(milliseconds: 50));
    
    emit(state.copyWith(isPlaying: true, status: TtsStatus.loading, clearPreviewingVoiceId: true));
    
    try {
      final voice = state.selectedVoice!;
      if (voice.voiceName != null) {
        await _ttsService.setVoice({"name": voice.voiceName!, "locale": voice.locale ?? ""});
      }
      await _ttsService.setPitch(voice.pitch);
      await _ttsService.setRate(voice.rate);
      
      emit(state.copyWith(status: TtsStatus.initial));
      
      await _ttsService.speak(state.text);
      
      if (!isClosed) {
        emit(state.copyWith(isPlaying: false));
      }
    } catch (e) {
      if (!isClosed) {
        emit(state.copyWith(
          isPlaying: false,
          status: TtsStatus.error,
          errorMessage: 'Playback failed: $e',
        ));
      }
    }
  }

  Future<void> stop() async {
    await _ttsService.stop();
    emit(state.copyWith(
      isPlaying: false, 
      clearPreviewingVoiceId: true,
      clearPlayingHistoryItemId: true,
    ));
  }

  Future<void> previewVoice(CustomVoice voice) async {
    // 1. If clicking the same voice, stop and clear.
    if (state.previewingVoiceId == voice.id) {
      await stop();
      return;
    }

    // 2. Stop any ongoing speech.
    await _ttsService.stop();
    // Tiny delay for engine stability
    await Future.delayed(const Duration(milliseconds: 50));
    
    // 3. Mark the new voice as previewing.
    emit(state.copyWith(
      previewingVoiceId: voice.id, 
      isPlaying: false,
      status: TtsStatus.initial,
    ));

    try {
      if (voice.voiceName != null) {
        await _ttsService.setVoice({"name": voice.voiceName!, "locale": voice.locale ?? ""});
      }
      await _ttsService.setPitch(voice.pitch);
      await _ttsService.setRate(voice.rate);
      
      // 4. Speak.
      await _ttsService.speak("Hello, this is a preview of ${voice.name}");
      
      // 5. Check if we are still on the SAME voice before clearing.
      // If the user clicked another voice during 'speak', state.previewingVoiceId will have changed.
      if (!isClosed && state.previewingVoiceId == voice.id) {
        emit(state.copyWith(clearPreviewingVoiceId: true));
      }
    } catch (e) {
      if (!isClosed && state.previewingVoiceId == voice.id) {
        emit(state.copyWith(clearPreviewingVoiceId: true));
      }
    }
  }

  Future<void> download(String fileName, {bool saveToHistory = true}) async {
    if (state.text.isEmpty || state.selectedVoice == null) return;

    emit(state.copyWith(status: TtsStatus.loading));
    try {
      final voice = state.selectedVoice!;
      if (voice.voiceName != null) {
        await _ttsService.setVoice({"name": voice.voiceName!, "locale": voice.locale ?? ""});
      }
      await _ttsService.setPitch(voice.pitch);
      await _ttsService.setRate(voice.rate);

      final safeFileName = fileName.isEmpty ? 'Audio_${DateTime.now().millisecondsSinceEpoch}' : fileName;
      final path = await _ttsService.synthesizeToFile(state.text, safeFileName);
      
      if (path != null) {
        if (saveToHistory) {
          final historyItem = HistoryItem(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            text: state.text,
            voiceId: voice.id,
            voiceName: voice.name,
            fileName: safeFileName,
            createdAt: DateTime.now(),
          );
          await _storageService.saveHistoryItem(historyItem);
          final updatedHistory = await _storageService.getHistory();
          emit(state.copyWith(status: TtsStatus.success, audioPath: path, history: updatedHistory));
        } else {
          emit(state.copyWith(status: TtsStatus.success, audioPath: path));
        }
      } else {
        emit(state.copyWith(
          status: TtsStatus.error,
          errorMessage: 'Failed to save audio file.',
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        status: TtsStatus.error,
        errorMessage: 'Failed to download speech: $e',
      ));
    }
  }

  Future<void> deleteHistory(String id) async {
    await _storageService.deleteHistoryItem(id);
    final updatedHistory = await _storageService.getHistory();
    emit(state.copyWith(history: updatedHistory));
  }

  Future<void> playHistoryItem(HistoryItem item) async {
    // If clicking the same item, stop it
    if (state.playingHistoryItemId == item.id && state.isPlaying) {
      await stop();
      return;
    }

    await _ttsService.stop();
    await Future.delayed(const Duration(milliseconds: 50));

    emit(state.copyWith(
      playingHistoryItemId: item.id,
      isPlaying: true,
      clearPreviewingVoiceId: true,
    ));

    try {
      final allVoices = [...state.customVoices, ...state.systemVoices];
      final voice = allVoices.firstWhere(
        (v) => v.id == item.voiceId,
        orElse: () => allVoices.isNotEmpty ? allVoices.first : const CustomVoice(id: 'default', name: 'Default', pitch: 1.0, rate: 0.5),
      );

      if (voice.voiceName != null) {
        await _ttsService.setVoice({"name": voice.voiceName!, "locale": voice.locale ?? ""});
      }
      await _ttsService.setPitch(voice.pitch);
      await _ttsService.setRate(voice.rate);

      await _ttsService.speak(item.text);

      if (!isClosed && state.playingHistoryItemId == item.id) {
        emit(state.copyWith(isPlaying: false, clearPlayingHistoryItemId: true));
      }
    } catch (e) {
      if (!isClosed && state.playingHistoryItemId == item.id) {
        emit(state.copyWith(isPlaying: false, clearPlayingHistoryItemId: true));
      }
    }
  }
}
