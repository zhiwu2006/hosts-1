import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../services/database_service.dart';
import '../models/recording_session.dart';

part 'recordings_list_provider.g.dart';

@riverpod
class RecordingsList extends _$RecordingsList {
  @override
  FutureOr<List<RecordingSession>> build() async {
    return DatabaseService().getRecordings();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => DatabaseService().getRecordings());
  }

  Future<void> delete(int id) async {
    await DatabaseService().deleteRecording(id);
    await refresh();
  }

  Future<void> add(RecordingSession session) async {
    await DatabaseService().insertRecording(session);
    await refresh();
  }
}
