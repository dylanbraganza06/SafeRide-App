class AppConstants {
  AppConstants._();

  static const String appName = 'SafeRide';
  static const String appTagline = 'AI-Powered Driver Safety Analysis';

  // Firestore collections
  static const String usersCollection = 'users';
  static const String driversCollection = 'drivers';
  static const String ridesSubCollection = 'rides';

  // Cloud Function names
  static const String analyzeReviewFunction = 'analyzeReview';
  static const String sendSOSFunction = 'sendSOS';

  // ── Score classification thresholds (UPDATED) ──────────────
  static const double excellentThreshold = 80.0;
  static const double goodThreshold      = 70.0;
  static const double moderateThreshold  = 50.0;

  // SOS long press duration
  static const int sosLongPressDuration = 3; // seconds

  // ── DPS weights ────────────────────────────────────────────
  static const double dpsSkillWeight       = 0.40;
  static const double dpsBehaviorWeight    = 0.35;
  static const double dpsCleanlinessWeight = 0.25;

  // ── ODS weights (UPDATED) ──────────────────────────────────
  static const double odsonTimeWeight      = 0.45;
  static const double odsAcceptanceWeight  = 0.35;
  static const double odsCancellationWeight = 0.10;

  // ── Incident risk weights (UPDATED) ───────────────────────
  static const double incidentAccWeight   = 25.0;
  static const double incidentSpeedWeight = 18.0;
  static const double incidentPanicWeight = 10.0;

  // ── Final score weights (UPDATED) ─────────────────────────
  static const double finalScoreDPSWeight  = 0.35;
  static const double finalScoreCSIWeight  = 0.25;
  static const double finalScoreODSWeight  = 0.20;
  static const double finalScoreRiskWeight = 0.20;

  // ── Review risk weights ────────────────────────────────────
  static const double riskKeywordWeight = 0.25;
  static const double keywordRiskCap    = 100.0;

  // ── Experience bonus multiplier (UPDATED) ─────────────────
  static const double experienceBonusMultiplier = 3.0;
}