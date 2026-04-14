import 'dart:math';
import '../constants/app_constants.dart';

class SafetyCalculator {
  SafetyCalculator._();

  /// Main entry point — accepts the driver's calculation map which
  /// now includes populated BEFORE this is called.
  static Map<String, double> calculate(Map<String, dynamic> driverData) {
    final rides      = driverData['rides']       as List<Map<String, dynamic>>? ?? [];
    final driverInfo = driverData['driver_info'] as Map<String, dynamic>?       ?? {};
    final gptData    = driverData['gpt_analysis'] as Map<String, dynamic>?      ?? {};

    if (rides.isEmpty) {
      return _defaults();
    }

    final n = rides.length.toDouble();

    // ── Average ratings ──────────────────────────────────────
    final avgSkill = _avg(rides, 'driving_skill_rating');
    final avgBehavior = _avg(rides, 'behavior_rating');
    final avgCleanliness = _avg(rides, 'cleanliness_rating');

    // ── Operational rates ────────────────────────────────────
    // Values in dataset are on 1–5 scale; normalise to 0–1 for formula
    final rawOnTime      = _avg(rides, 'on_time_pickup_rate');
    final rawAcceptance  = _avg(rides, 'acceptance_rate');
    final rawCancellation = _avg(rides, 'cancellation_rate');

    // If values are already 0–1 keep them; if 1–5 scale divide by 5
    final normOnTime       = rawOnTime      > 1 ? rawOnTime      / 5 : rawOnTime;
    final normAcceptance   = rawAcceptance  > 1 ? rawAcceptance  / 5 : rawAcceptance;
    final normCancellation = rawCancellation > 1 ? rawCancellation / 5 : rawCancellation;

    // ── DPS ──────────────────────────────────────────────────
    final dps = (AppConstants.dpsSkillWeight       * avgSkill +
                 AppConstants.dpsBehaviorWeight    * avgBehavior +
                 AppConstants.dpsCleanlinessWeight * avgCleanliness) * 20;

    // ── CSI ──────────────────────────────────────────────────
    final csi = ((avgSkill + avgBehavior + avgCleanliness) / 3) * 20;

    // ── ODS (UPDATED formula) ─────────────────────────────────
    final ods = (AppConstants.odsonTimeWeight      * normOnTime +
                 AppConstants.odsAcceptanceWeight  * normAcceptance -
                 AppConstants.odsCancellationWeight * normCancellation) * 100;

    // ── Incident counts ──────────────────────────────────────
    final totalTrips     = (driverInfo['total_trips'] as num?)?.toDouble() ?? n;
    final totalAccidents = _sum(rides, 'accident_count');
    final totalSpeeding  = _sum(rides, 'speeding_reports');
    final totalPanic     = _sum(rides, 'panic_button_usage');

    final accRate   = totalAccidents / totalTrips;
    final speedRate = totalSpeeding  / totalTrips;
    final panicRate = totalPanic     / totalTrips;

    // ── Incident Risk (UPDATED weights) ──────────────────────
    final incidentRisk = AppConstants.incidentAccWeight   * log(1 + accRate)   +
                         AppConstants.incidentSpeedWeight * log(1 + speedRate) +
                         AppConstants.incidentPanicWeight * log(1 + panicRate);

    // ── Review / GPT Risk (UPDATED formula) ──────────────────
    // gpt_analysis now holds AGGREGATE counts across ALL reviews,
    // set by the DriverSearchNotifier BEFORE score is computed.
    final highSev   = (gptData['high_severity']   as num?)?.toDouble() ?? 0;
    final medSev    = (gptData['medium_severity'] as num?)?.toDouble() ?? 0;
    final lowSev    = (gptData['low_severity']    as num?)?.toDouble() ?? 0;

    final reviewRiskScore  = 5 * highSev + 3 * medSev + 1 * lowSev;
    final keywordRiskRate  = reviewRiskScore / n;            // per-ride average
    final keywordRiskIndex = min(keywordRiskRate * 5, 100.0); // capped at 100

    // ── Total Risk ───────────────────────────────────────────
    final totalRisk = incidentRisk + AppConstants.riskKeywordWeight * keywordRiskIndex;

    // ── Experience Bonus (UPDATED multiplier) ────────────────
    final yearsExp        = (driverInfo['years_of_experience'] as num?)?.toDouble() ?? 0;
    final experienceBonus = AppConstants.experienceBonusMultiplier * log(1 + yearsExp);

    // ── Final Score (UPDATED weights) ────────────────────────
    double finalScore = AppConstants.finalScoreDPSWeight  * dps  +
                        AppConstants.finalScoreCSIWeight  * csi  +
                        AppConstants.finalScoreODSWeight  * ods  -
                        AppConstants.finalScoreRiskWeight * totalRisk +
                        experienceBonus;

    finalScore = finalScore.clamp(0.0, 100.0);

    return {
      'finalScore':       finalScore,
      'dps':              dps.clamp(0.0, 100.0),
      'csi':              csi.clamp(0.0, 100.0),
      'ods':              ods.clamp(0.0, 100.0),
      'totalRisk':        totalRisk,
      'incidentRisk':     incidentRisk,
      'experienceBonus':  experienceBonus,
      'reviewRiskScore':  reviewRiskScore,
      'keywordRiskIndex': keywordRiskIndex,
      'accRate':          accRate,
      'speedRate':        speedRate,
      'panicRate':        panicRate,
      'avgSkill':         avgSkill,
      'avgBehavior':      avgBehavior,
      'avgCleanliness':   avgCleanliness,
    };
  }

  // ── Classification (UPDATED thresholds) ─────────────────────
  static String classify(double score) {
    if (score >= AppConstants.excellentThreshold) return 'Excellent'; // 85+
    if (score >= AppConstants.goodThreshold)      return 'Good';      // 70+
    if (score >= AppConstants.moderateThreshold)  return 'Moderate';  // 50+
    return 'Risky';
  }

  // ── Helpers ──────────────────────────────────────────────────
  static double _avg(List<Map<String, dynamic>> rides, String key) {
    if (rides.isEmpty) return 0;
    return _sum(rides, key) / rides.length;
  }

  static double _sum(List<Map<String, dynamic>> rides, String key) {
    return rides
        .map((r) => (r[key] as num?)?.toDouble() ?? 0.0)
        .fold(0.0, (a, b) => a + b);
  }

  static Map<String, double> _defaults() => {
    'finalScore':       50.0,
    'dps':              50.0,
    'csi':              50.0,
    'ods':              50.0,
    'totalRisk':        0.0,
    'incidentRisk':     0.0,
    'experienceBonus':  0.0,
    'reviewRiskScore':  0.0,
    'keywordRiskIndex': 0.0,
    'accRate':          0.0,
    'speedRate':        0.0,
    'panicRate':        0.0,
    'avgSkill':         3.0,
    'avgBehavior':      3.0,
    'avgCleanliness':   3.0,
  };
}