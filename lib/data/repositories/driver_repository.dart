import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/driver_model.dart';
import '../../core/constants/app_constants.dart';


class DriverRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<DriverModel?> getDriverByCabNumber(String cabNumber) async {
    try {
      final query = await _firestore
          .collection(AppConstants.driversCollection)
          .where('cab_number', isEqualTo: cabNumber.trim().toUpperCase())
          .limit(1)
          .get();

      if (query.docs.isEmpty) return null;

      final doc = query.docs.first;
      final driver = DriverModel.fromMap(doc.data());

      // Fetch rides subcollection
      final ridesQuery = await _firestore
          .collection(AppConstants.driversCollection)
          .doc(doc.id)
          .collection(AppConstants.ridesSubCollection)
          .get();

      final rides = ridesQuery.docs
          .map((r) => RideModel.fromMap(r.data()))
          .toList();

      return driver.copyWith(rides: rides);
    } catch (e) {
      throw Exception('Failed to fetch driver: $e');
    }
  }

  Future<DriverModel?> getDriverById(String driverId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.driversCollection)
          .doc(driverId)
          .get();

      if (!doc.exists) return null;

      final driver = DriverModel.fromMap(doc.data()!);

      final ridesQuery = await _firestore
          .collection(AppConstants.driversCollection)
          .doc(driverId)
          .collection(AppConstants.ridesSubCollection)
          .get();

      final rides = ridesQuery.docs
          .map((r) => RideModel.fromMap(r.data()))
          .toList();

      return driver.copyWith(rides: rides);
    } catch (e) {
      throw Exception('Failed to fetch driver: $e');
    }
  }

  Future<String> addFeedback({
    required String driverId,
    required RideModel ride,
  }) async {
    try {
      final docRef = await _firestore
          .collection(AppConstants.driversCollection)
          .doc(driverId)
          .collection(AppConstants.ridesSubCollection)
          .add(ride.toMap());

      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add feedback: $e');
    }
  }

  Future<void> updateRideGptAnalysis({
    required String driverId,
    required String rideId,
    required GptAnalysisModel analysis,
  }) async {
    try {
      await _firestore
          .collection(AppConstants.driversCollection)
          .doc(driverId)
          .collection(AppConstants.ridesSubCollection)
          .doc(rideId)
          .update({'gpt_analysis': analysis.toMap()});
    } catch (e) {
      throw Exception('Failed to update GPT analysis: $e');
    }
  }

  /// Seed driver data from JSON (used for initial setup)
  Future<void> seedDrivers(List<Map<String, dynamic>> drivers, List<Map<String, dynamic>> rides) async {
    final batch = _firestore.batch();
    
    for (final driver in drivers) {
      final driverRef = _firestore
          .collection(AppConstants.driversCollection)
          .doc(driver['driver_id']);
      batch.set(driverRef, driver);
    }
    
    await batch.commit();

    // Seed rides in batches
    for (int i = 0; i < rides.length; i += 500) {
      final chunk = rides.sublist(i, i + 500 > rides.length ? rides.length : i + 500);
      final rideBatch = _firestore.batch();
      
      for (final ride in chunk) {
        final rideRef = _firestore
            .collection(AppConstants.driversCollection)
            .doc(ride['driver_id'])
            .collection(AppConstants.ridesSubCollection)
            .doc(ride['ride_id']);
        rideBatch.set(rideRef, ride);
      }
      
      await rideBatch.commit();
    }
  }
}
