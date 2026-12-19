import 'package:record/record.dart';

final recorder = AudioRecorder();

void main(){
final recorder = AudioRecorder();
if (await recorder.hasPermission()) {
  // Permission granted, proceed with recording.
} else {
  // Permission denied.
}
}
