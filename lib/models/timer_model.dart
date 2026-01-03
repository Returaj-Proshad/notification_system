// models/timer_model.dart
import 'dart:async';

class TimerModel {
  final int id;
  int remainingSeconds;
  final int totalSeconds;
  Timer? timer;
  final String title;

  TimerModel({
    required this.id,
    required this.totalSeconds,
    required this.title,
  }) : remainingSeconds = totalSeconds;

  void startTimer({
    required Function(int) onTick,
    required Function onComplete,
  }) {
    timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (remainingSeconds <= 0) {
        timer.cancel();
        onComplete();
        return;
      }
      remainingSeconds--;
      onTick(remainingSeconds);
    });
  }

  void cancelTimer() {
    timer?.cancel();
    timer = null;
  }

  String get formattedTime {
    final minutes = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  double get progress => 1.0 - (remainingSeconds / totalSeconds);

  @override
  String toString() {
    return 'TimerModel(id: $id, remaining: $remainingSeconds/$totalSeconds)';
  }

  // Add equality check for proper state management
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TimerModel &&
        other.id == id &&
        other.remainingSeconds == remainingSeconds &&
        other.totalSeconds == totalSeconds &&
        other.title == title;
  }

  @override
  int get hashCode {
    return Object.hash(id, remainingSeconds, totalSeconds, title);
  }
}
