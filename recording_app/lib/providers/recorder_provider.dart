import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../services/audio_service.dart';
import '../models/recording_session.dart';
import 'recordings_list_provider.dart';

part 'recorder_provider.g.dart';

enum RecorderState { idle, recording, paused }

@riverpod
class Recorder extends _$Recorder {
  final AudioService _audioService = AudioService();
  Timer? _timer;
  int _seconds = 0;
  String? _currentFilePath;
  bool _isInternal = false;

  @override
  RecorderState build() {
    return RecorderState.idle;
  }

  int get duration => _seconds;
  bool get isInternal => _isInternal;

  Future<void> start({required bool isInternal}) async {
    _isInternal = isInternal;
    _currentFilePath = await _audioService.startRecording(isInternal: isInternal);
    state = RecorderState.recording;
    _seconds = 0;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _seconds++;
      // Notify listeners if needed, usually via a separate StreamProvider or mutable state object
      // For simplicity, we assume the UI polls 'duration' or we force rebuild
      // But riverpod state needs to change to trigger rebuild.
      // Ideally split 'timer' into its own provider or state class.
      ref.notifyListeners();
    });
  }

  Future<void> stop() async {
    await _audioService.stopRecording();
    _timer?.cancel();
    state = RecorderState.idle;

    if (_currentFilePath != null) {
      final session = RecordingSession(
        filePath: _currentFilePath!,
        fileName: _currentFilePath!.split('/').last,
        duration: _seconds,
        createdAt: DateTime.now(),
        mode: _isInternal ? RecordingMode.internal : RecordingMode.mic,
      );

      ref.read(recordingsListProvider.notifier).add(session);
    }
  }
}
