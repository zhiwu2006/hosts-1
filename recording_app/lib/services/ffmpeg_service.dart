import 'package:ffmpeg_kit_flutter_audio/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_audio/return_code.dart';
import 'package:path/path.dart';

class FFmpegService {
  Future<String?> cutAudio(String inputPath, double startTime, double endTime) async {
    final String outputPath = inputPath.replaceAll('.wav', '_cut.wav');

    // -ss start_time -to end_time -c copy might fail if keyframes are weird, but for WAV it's fine.
    // using -t (duration) is safer: duration = end - start
    double duration = endTime - startTime;

    final command = "-i $inputPath -ss $startTime -t $duration -c copy $outputPath";

    final session = await FFmpegKit.execute(command);
    final returnCode = await session.getReturnCode();

    if (ReturnCode.isSuccess(returnCode)) {
      return outputPath;
    } else {
      print("FFmpeg failed: ${await session.getFailStackTrace()}");
      return null;
    }
  }
}
