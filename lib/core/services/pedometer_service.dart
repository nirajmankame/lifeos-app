import 'dart:async';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';

/// Reads Android hardware step counter with graceful fallback to manual logging.
class PedometerService {
  PedometerService._();
  static final PedometerService instance = PedometerService._();

  StreamSubscription<StepCount>? _subscription;

  Future<bool> requestActivityPermission() async {
    try {
      final status = await Permission.activityRecognition.request();
      return status.isGranted;
    } catch (_) {
      return false;
    }
  }

  void startListening({required void Function(int sensorSteps) onSteps}) {
    _subscription?.cancel();
    try {
      _subscription = Pedometer.stepCountStream.listen(
        (event) => onSteps(event.steps),
        onError: (_) {},
      );
    } catch (_) {
      // Sensor unavailable on emulator or test environment.
    }
  }

  void stop() {
    _subscription?.cancel();
    _subscription = null;
  }
}
