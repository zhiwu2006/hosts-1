enum RecordingMode {
  mic,
  internal,
}

class RecordingSession {
  final int? id;
  final String filePath;
  final String fileName;
  final int duration; // in seconds
  final DateTime createdAt;
  final RecordingMode mode;
  final String? transcription;

  RecordingSession({
    this.id,
    required this.filePath,
    required this.fileName,
    required this.duration,
    required this.createdAt,
    required this.mode,
    this.transcription,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'file_path': filePath,
      'file_name': fileName,
      'duration': duration,
      'created_at': createdAt.millisecondsSinceEpoch,
      'mode': mode.index,
      'transcription': transcription,
    };
  }

  factory RecordingSession.fromMap(Map<String, dynamic> map) {
    return RecordingSession(
      id: map['id'],
      filePath: map['file_path'],
      fileName: map['file_name'],
      duration: map['duration'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']),
      mode: RecordingMode.values[map['mode']],
      transcription: map['transcription'],
    );
  }
}
