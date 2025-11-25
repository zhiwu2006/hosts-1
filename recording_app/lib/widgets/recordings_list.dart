import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/recordings_list_provider.dart';
import '../models/recording_session.dart';
import '../screens/editor_screen.dart';

class RecordingsListWidget extends ConsumerWidget {
  const RecordingsListWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recordingsAsync = ref.watch(recordingsListProvider);

    return recordingsAsync.when(
      data: (recordings) {
        if (recordings.isEmpty) {
          return const Center(child: Text("暂无录音文件"));
        }
        return ListView.builder(
          itemCount: recordings.length,
          itemBuilder: (context, index) {
            final recording = recordings[index];
            return Dismissible(
              key: Key(recording.id.toString()),
              direction: DismissDirection.endToStart,
              onDismissed: (_) {
                ref.read(recordingsListProvider.notifier).delete(recording.id!);
              },
              background: Container(
                color: Colors.red,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              child: ListTile(
                leading: Icon(
                  recording.mode == RecordingMode.internal
                      ? Icons.phonelink_ring
                      : Icons.mic,
                  color: Colors.deepPurple,
                ),
                title: Text(recording.fileName),
                subtitle: Text(
                  "${DateFormat('yyyy-MM-dd HH:mm').format(recording.createdAt)} · ${recording.duration}s",
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditorScreen(recording: recording),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }
}
