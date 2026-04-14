import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/driver_repository.dart';
import '../../data/datasources/cloud_functions_datasource.dart';
import '../../data/models/driver_model.dart';
import '../../data/models/safety_score_model.dart';
import '../../core/utils/safety_calculator.dart';

final driverRepositoryProvider = Provider<DriverRepository>((ref) {
  return DriverRepository();
});

final cloudFunctionsProvider = Provider<CloudFunctionsDataSource>((ref) {
  return CloudFunctionsDataSource();
});

// ── Current active driver ──────────────────────────────────────
final currentDriverProvider = StateProvider<DriverModel?>((ref) => null);

// ── GPT analysis loading state ────────────────────────────────
// Separate flag so the UI can show "Analysing reviews..." step
final gptAnalysisLoadingProvider = StateProvider<bool>((ref) => false);

// ──────────────────────────────────────────────────────────────
// DRIVER SEARCH — now includes GPT analysis of ALL reviews
// ──────────────────────────────────────────────────────────────
class DriverSearchNotifier extends StateNotifier<AsyncValue<DriverModel?>> {
  final DriverRepository _repo;
  final CloudFunctionsDataSource _gpt;

  DriverSearchNotifier(this._repo, this._gpt)
      : super(const AsyncValue.data(null));

  Future<void> searchByCabNumber(String cabNumber) async {
    state = const AsyncValue.loading();
    try {
      // ── Step 1: Fetch driver + all rides from Firestore ────
      final driver = await _repo.getDriverByCabNumber(cabNumber);

      if (driver == null) {
        state = AsyncValue.error(
          'No driver found with cab number: $cabNumber',
          StackTrace.current,
        );
        return;
      }

      // ── Step 2: Extract all review texts ──────────────────
      final reviews = driver.rides
          .map((r) => r.reviewText ?? '')
          .where((t) => t.trim().isNotEmpty)
          .toList();

      // ── Step 3: Send ALL reviews to GPT in one call ────────
      final gptAnalysis = await _gpt.analyzeAllReviews(reviews);

      // ── Step 4: Attach aggregate GPT result to driver ─────
      final enrichedDriver = driver.copyWith(
        gptAnalysis: gptAnalysis,
      );

      state = AsyncValue.data(enrichedDriver);
    } catch (e) {
      state = AsyncValue.error(e.toString(), StackTrace.current);
    }
  }

  void reset() => state = const AsyncValue.data(null);
}

final driverSearchProvider =
    StateNotifierProvider<DriverSearchNotifier, AsyncValue<DriverModel?>>(
        (ref) {
  return DriverSearchNotifier(
    ref.read(driverRepositoryProvider),
    ref.read(cloudFunctionsProvider),
  );
});

// ── Safety score — computed after GPT analysis is attached ────
final safetyScoreProvider = Provider<SafetyScoreModel?>((ref) {
  final driverState = ref.watch(driverSearchProvider);
  return driverState.when(
    data: (driver) {
      if (driver == null) return null;
      // toCalculationMap() now includes gpt_analysis from the enriched driver
      final scores = SafetyCalculator.calculate(driver.toCalculationMap());
      final classification =
          SafetyCalculator.classify(scores['finalScore']!);
      return SafetyScoreModel.fromMap(scores, classification);
    },
    loading: () => null,
    error:   (_, __) => null,
  );
});

// ──────────────────────────────────────────────────────────────
// FEEDBACK — GPT analysis still runs per review on submit
// (stores single-ride analysis for record-keeping in Firestore)
// ──────────────────────────────────────────────────────────────
class FeedbackNotifier extends StateNotifier<AsyncValue<bool>> {
  final DriverRepository _driverRepo;
  final CloudFunctionsDataSource _cloudFunctions;

  FeedbackNotifier(this._driverRepo, this._cloudFunctions)
      : super(const AsyncValue.data(false));

  Future<void> submitFeedback({
    required String driverId,
    required double behaviorRating,
    required double drivingSkillRating,
    required double cleanlinessRating,
    required int speedingReports,
    String? reviewText,
    required double acceptanceRate,
    required double cancellationRate,
    required double onTimePickupRate,
  }) async {
    state = const AsyncValue.loading();
    try {
      final ride = RideModel(
        rideId:            '',
        driverId:          driverId,
        reviewText:        reviewText,
        avgTripDuration:   0,
        avgTripDistance:   0,
        acceptanceRate:    acceptanceRate,
        cancellationRate:  cancellationRate,
        onTimePickupRate:  onTimePickupRate,
        cleanlinessRating: cleanlinessRating,
        behaviorRating:    behaviorRating,
        drivingSkillRating: drivingSkillRating,
        accidentCount:     0,
        speedingReports:   speedingReports,
        panicButtonUsage:  0,
      );

      final rideId = await _driverRepo.addFeedback(
        driverId: driverId,
        ride: ride,
      );

      // Per-ride GPT analysis stored for record-keeping
      if (reviewText != null && reviewText.isNotEmpty) {
        final analysis = await _cloudFunctions.analyzeReview(reviewText);
        await _driverRepo.updateRideGptAnalysis(
          driverId: driverId,
          rideId:   rideId,
          analysis: analysis,
        );
      }

      state = const AsyncValue.data(true);
    } catch (e) {
      state = AsyncValue.error(e.toString(), StackTrace.current);
    }
  }

  void reset() => state = const AsyncValue.data(false);
}

final feedbackNotifierProvider =
    StateNotifierProvider<FeedbackNotifier, AsyncValue<bool>>((ref) {
  return FeedbackNotifier(
    ref.read(driverRepositoryProvider),
    ref.read(cloudFunctionsProvider),
  );
});