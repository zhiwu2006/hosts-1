import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';

class AudioService {
  static const MethodChannel _channel = MethodChannel('com.example.recording_app/audio');

  Future<String> startRecording({required bool isInternal}) async {
    // Request permissions
    Map<Permission, PermissionStatus> statuses = await [
      Permission.microphone,
      Permission.storage, // For Android < 10 or specific scoped storage needs
      Permission.notification,
    ].request();

    if (statuses[Permission.microphone] != PermissionStatus.granted) {
      throw Exception("Microphone permission denied");
    }

    final directory = await getExternalStorageDirectory();
    if (directory == null) {
      throw Exception("Cannot access external storage");
    }

    final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    final String fileName = "rec_$timestamp.wav";
    final String filePath = "${directory.path}/$fileName";

    if (isInternal) {
      // Trigger internal recording via native intent
      await _channel.invokeMethod('startInternalRecording', {'path': filePath});
    } else {
      await _channel.invokeMethod('startMicRecording', {'path': filePath});
    }

    return filePath;
  }

  Future<void> stopRecording() async {
    await _channel.invokeMethod('stopRecording');
  }
}
