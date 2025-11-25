import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class WhisperService {
  final String apiKey;
  final String model; // e.g. "whisper-1"
  final String language;

  WhisperService({
    required this.apiKey,
    this.model = 'whisper-1',
    this.language = 'zh', // Default Chinese
  });

  Future<String> transcribe(String filePath) async {
    final uri = Uri.parse('https://api.openai.com/v1/audio/transcriptions');

    final request = http.MultipartRequest('POST', uri)
      ..headers['Authorization'] = 'Bearer $apiKey'
      ..fields['model'] = model
      ..fields['language'] = language
      ..files.add(await http.MultipartFile.fromPath('file', filePath));

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      final json = jsonDecode(responseBody);
      return json['text'];
    } else {
      throw Exception('Whisper API Error: ${response.statusCode} - $responseBody');
    }
  }
}
