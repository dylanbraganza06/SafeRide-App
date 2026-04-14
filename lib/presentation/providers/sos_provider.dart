import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../../data/datasources/cloud_functions_datasource.dart';
import '../../data/models/driver_model.dart';
import '../../data/models/user_model.dart';
import 'driver_provider.dart';

enum SOSStatus { idle, locating, sending, sent, failed }

class SOSState {
  final SOSStatus status;
  final String? message;
  final Position? location;

  const SOSState({
    this.status = SOSStatus.idle,
    this.message,
    this.location,
  });

  SOSState copyWith({SOSStatus? status, String? message, Position? location}) {
    return SOSState(
      status: status ?? this.status,
      message: message ?? this.message,
      location: location ?? this.location,
    );
  }
}

class SOSNotifier extends StateNotifier<SOSState> {
  final CloudFunctionsDataSource _cloudFunctions;

  SOSNotifier(this._cloudFunctions) : super(const SOSState());

  Future<void> triggerSOS({
    required UserModel user,
    required DriverModel driver,
  }) async {
    state = const SOSState(status: SOSStatus.locating, message: 'Getting your location...');

    try {
      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          state = const SOSState(
            status: SOSStatus.failed,
            message: 'Location permission denied. Enable it in Settings.',
          );
          return;
        }
      }

      // Get current position
      final position = await Geolocator.getCurrentPosition(
  desiredAccuracy: LocationAccuracy.high,
);

      state = SOSState(
        status: SOSStatus.sending,
        message: 'Sending emergency alert...',
        location: position,
      );

      // Send SOS via cloud function
      final success = await _cloudFunctions.sendSOS(
        latitude: position.latitude,
        longitude: position.longitude,
        user: user,
        driver: driver,
      );

      if (success) {
        state = SOSState(
          status: SOSStatus.sent,
          message:
              'SOS sent to ${user.emergencyContactName}! Help is on the way.',
          location: position,
        );
      } else {
        state = const SOSState(
          status: SOSStatus.failed,
          message: 'Failed to send SOS. Please call emergency services directly.',
        );
      }
    } catch (e) {
      state = SOSState(
        status: SOSStatus.failed,
        message: 'Error: ${e.toString()}',
      );
    }
  }

  void reset() {
    state = const SOSState();
  }
}

final sosNotifierProvider = StateNotifierProvider<SOSNotifier, SOSState>((ref) {
  return SOSNotifier(ref.read(cloudFunctionsProvider));
});
