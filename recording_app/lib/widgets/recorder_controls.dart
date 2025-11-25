import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/recorder_provider.dart';

class RecorderControls extends ConsumerWidget {
  const RecorderControls({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recorderState = ref.watch(recorderProvider);
    final recorderNotifier = ref.read(recorderProvider.notifier);
    // Note: To watch duration, we'd need a separate provider or stream as per previous comment.
    // For now, we assume recorderProvider notifies on tick, so this rebuilds.
    final duration = recorderNotifier.duration;

    String formatDuration(int seconds) {
      final m = (seconds ~/ 60).toString().padLeft(2, '0');
      final s = (seconds % 60).toString().padLeft(2, '0');
      return "$m:$s";
    }

    return Container(
      color: Colors.black87,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              recorderState == RecorderState.recording ? formatDuration(duration) : "00:00",
              style: const TextStyle(fontSize: 48, color: Colors.white, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            if (recorderState == RecorderState.idle) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                   _RecordButton(
                    label: "麦克风录音",
                    icon: Icons.mic,
                    color: Colors.redAccent,
                    onTap: () => recorderNotifier.start(isInternal: false),
                  ),
                   _RecordButton(
                    label: "系统内录",
                    icon: Icons.phonelink_ring,
                    color: Colors.blueAccent,
                    onTap: () => recorderNotifier.start(isInternal: true),
                  ),
                ],
              ),
            ] else ...[
              FloatingActionButton.large(
                backgroundColor: Colors.red,
                child: const Icon(Icons.stop, size: 40, color: Colors.white),
                onPressed: () => recorderNotifier.stop(),
              ),
              const SizedBox(height: 10),
              Text(
                recorderNotifier.isInternal ? "正在内录..." : "正在录音...",
                style: const TextStyle(color: Colors.white70),
              ),
            ]
          ],
        ),
      ),
    );
  }
}

class _RecordButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _RecordButton({required this.label, required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: CircleAvatar(
            radius: 35,
            backgroundColor: color,
            child: Icon(icon, color: Colors.white, size: 30),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(color: Colors.white)),
      ],
    );
  }
}
