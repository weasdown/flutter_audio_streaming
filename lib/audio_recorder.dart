import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:logging/logging.dart';
import 'package:record/record.dart';

final Logger log = Logger('audio_recorder');

void main() async {
  Logger.root.level = Level.ALL; // defaults to Level.INFO
  Logger.root.onRecord.listen((record) {
    print('${record.level.name}: ${record.time}: ${record.message}');
  });
  // hierarchicalLoggingEnabled = true;

  final outputDir = 'output';
  final audioFilePath = '$outputDir/myRecording.wav';

  WidgetsFlutterBinding.ensureInitialized();

  final recorder = AudioRecorder();
  final recordConfig = RecordConfig(
    encoder: AudioEncoder.pcm16bits,
    sampleRate: 24000,
    numChannels: 1,
    autoGain: true,
    echoCancel: true,
    noiseSuppress: true,
  );

  String? outputPath;
  if (await recorder.hasPermission()) {
    // Permission granted, proceed with recording.
    log.fine('Permission granted');

    log.fine('Starting recording');
    await recorder.start(recordConfig, path: audioFilePath);

    final delay = 2;
    log.fine('Waiting $delay seconds...');
    await Future.delayed(Duration(seconds: delay), () async {
      log.fine('Stopping recording...');
      outputPath = await recorder.stop();
    });
  } else {
    // Permission denied.
    log.warning('Permission denied!');
    throw RecordingPermissionDeniedException('record audio');
  }

  log.fine('Output path: "$outputPath"');
  log.finer('Disposing of recorder');
  recorder.dispose();
}

class RecordingPermissionDeniedException implements Exception {
  /// Creates a new `RecordingPermissionDeniedException`.
  const RecordingPermissionDeniedException([this.actionDescription]);

  final String? actionDescription;

  @override
  String toString() =>
      'RecordingPermissionDeniedException: permission denied${actionDescription != null ? ' to perform action $actionDescription' : ''}';
}
