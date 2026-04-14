class SafetyScoreModel {
  final double finalScore;
  final String classification;
  final double dps;
  final double csi;
  final double ods;
  final double totalRisk;
  final double incidentRisk;
  final double experienceBonus;
  final double reviewRiskScore;
  final double keywordRiskIndex;
  final double accRate;
  final double speedRate;
  final double panicRate;
  final double avgSkill;
  final double avgBehavior;
  final double avgCleanliness;

  const SafetyScoreModel({
    required this.finalScore,
    required this.classification,
    required this.dps,
    required this.csi,
    required this.ods,
    required this.totalRisk,
    required this.incidentRisk,
    required this.experienceBonus,
    required this.reviewRiskScore,
    required this.keywordRiskIndex,
    required this.accRate,
    required this.speedRate,
    required this.panicRate,
    required this.avgSkill,
    required this.avgBehavior,
    required this.avgCleanliness,
  });

  factory SafetyScoreModel.fromMap(Map<String, double> map, String classification) {
    return SafetyScoreModel(
      finalScore: map['finalScore'] ?? 0,
      classification: classification,
      dps: map['dps'] ?? 0,
      csi: map['csi'] ?? 0,
      ods: map['ods'] ?? 0,
      totalRisk: map['totalRisk'] ?? 0,
      incidentRisk: map['incidentRisk'] ?? 0,
      experienceBonus: map['experienceBonus'] ?? 0,
      reviewRiskScore: map['reviewRiskScore'] ?? 0,
      keywordRiskIndex: map['keywordRiskIndex'] ?? 0,
      accRate: map['accRate'] ?? 0,
      speedRate: map['speedRate'] ?? 0,
      panicRate: map['panicRate'] ?? 0,
      avgSkill: map['avgSkill'] ?? 0,
      avgBehavior: map['avgBehavior'] ?? 0,
      avgCleanliness: map['avgCleanliness'] ?? 0,
    );
  }
}
