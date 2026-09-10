import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../core/models/custom_voice.dart';
import '../../../services/storage_service.dart';
import '../../../services/tts_service.dart';

part 'custom_voice_state.dart';

class CustomVoiceCubit extends Cubit<CustomVoiceState> {
  final StorageService _storageService;
  final TtsService _ttsService;

  CustomVoiceCubit(
    this._storageService,
    this._ttsService, {
    CustomVoice? initialBaseVoice,
  }) : super(CustomVoiceState(baseVoice: initialBaseVoice));

  void setName(String name) => emit(state.copyWith(name: name));
  void setPitch(double pitch) => emit(state.copyWith(pitch: pitch));
  void setRate(double rate) => emit(state.copyWith(rate: rate));
  void setBaseVoice(CustomVoice baseVoice) => emit(state.copyWith(baseVoice: baseVoice));

  Future<void> previewVoice() async {
    if (state.baseVoice == null) return;
    
    emit(state.copyWith(isPreviewing: true));
    try {
      if (state.baseVoice!.voiceName != null) {
        await _ttsService.setVoice({
          "name": state.baseVoice!.voiceName!, 
          "locale": state.baseVoice!.locale ?? ""
        });
      } else if (state.baseVoice!.locale != null &&
          state.baseVoice!.locale!.isNotEmpty) {
        await _ttsService.setLanguage(state.baseVoice!.locale!);
      }
      await _ttsService.setPitch(state.pitch);
      await _ttsService.setRate(state.rate);
      await _ttsService.speak("This is how your custom voice will sound.");
      
      if (!isClosed) {
        emit(state.copyWith(isPreviewing: false));
      }
    } catch (e) {
      if (!isClosed) {
        emit(state.copyWith(isPreviewing: false));
      }
    }
  }

  Future<void> stopPreview() async {
    await _ttsService.stop();
    emit(state.copyWith(isPreviewing: false));
  }

  Future<void> saveVoice() async {
    if (state.name.isEmpty) return;
    
    final newVoice = CustomVoice(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: state.name,
      pitch: state.pitch,
      rate: state.rate,
      locale: state.baseVoice?.locale,
      voiceName: state.baseVoice?.voiceName,
    );

    await _storageService.saveCustomVoice(newVoice);
  }
}
