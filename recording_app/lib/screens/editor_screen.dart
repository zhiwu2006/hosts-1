import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/recording_session.dart';
import '../services/ffmpeg_service.dart';
import '../services/whisper_service.dart';
import '../providers/settings_provider.dart';
import '../widgets/audio_player_widget.dart';

class EditorScreen extends ConsumerStatefulWidget {
  final RecordingSession recording;

  const EditorScreen({super.key, required this.recording});

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  // Mock range values for UI demo since we don't have waveform widget setup fully
  RangeValues _range = const RangeValues(0, 100);
  bool _isProcessing = false;
  String? _transcription;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.recording.fileName),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _exportAudio,
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              height: 200,
              color: Colors.grey[200],
              child: const Center(child: Text("Waveform Placeholder (Requires visualizer setup)")),
            ),
            const SizedBox(height: 10),
            AudioPlayerWidget(filePath: widget.recording.filePath),
            const SizedBox(height: 20),
            Text("裁剪范围: ${_range.start.toInt()}s - ${_range.end.toInt()}s"),
            RangeSlider(
              values: _range,
              min: 0,
              max: widget.recording.duration.toDouble() > 0 ? widget.recording.duration.toDouble() : 100,
              onChanged: (values) {
                setState(() {
                  _range = values;
                });
              },
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.cut),
                  label: const Text("剪切导出"),
                  onPressed: _isProcessing ? null : _exportAudio,
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.text_fields),
                  label: const Text("转写文字"),
                  onPressed: _isProcessing ? null : _transcribeAudio,
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (_isProcessing) const LinearProgressIndicator(),
            if (_transcription != null) ...[
              const Divider(),
              const Text("转写结果:", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Expanded(
                child: SingleChildScrollView(
                  child: Text(_transcription!),
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }

  Future<void> _exportAudio() async {
    setState(() => _isProcessing = true);
    final outputPath = await FFmpegService().cutAudio(
      widget.recording.filePath,
      _range.start,
      _range.end,
    );
    setState(() => _isProcessing = false);

    if (outputPath != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("已保存到: $outputPath")),
      );
    }
  }

  Future<void> _transcribeAudio() async {
    final settings = await ref.read(settingsProvider.future);
    final apiKey = settings['apiKey'];

    if (apiKey == null || apiKey.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
           const SnackBar(content: Text("请先在设置中配置 Whisper API Key")),
        );
      }
      return;
    }

    setState(() => _isProcessing = true);
    try {
      final service = WhisperService(
        apiKey: apiKey,
        language: settings['language'] ?? 'zh',
      );
      final text = await service.transcribe(widget.recording.filePath);
      setState(() {
        _transcription = text;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("转写失败: $e")),
        );
      }
    } finally {
      setState(() => _isProcessing = false);
    }
  }
}
