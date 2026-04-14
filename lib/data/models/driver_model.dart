class DriverModel {
  final String driverId;
  final String driverName;
  final int age;
  final String gender;
  final String phoneNo;
  final String cabNumber;
  final String cabModel;
  final String cabColor;
  final int yearsOfExperience;
  final int totalTrips;
  final double? cachedSafetyScore;
  final String? cachedClassification;
  final List<RideModel> rides;
  final GptAnalysisModel? gptAnalysis;

  const DriverModel({
    required this.driverId,
    required this.driverName,
    required this.age,
    required this.gender,
    required this.phoneNo,
    required this.cabNumber,
    required this.cabModel,
    required this.cabColor,
    required this.yearsOfExperience,
    required this.totalTrips,
    this.cachedSafetyScore,
    this.cachedClassification,
    this.rides = const [],
    this.gptAnalysis,
  });

  factory DriverModel.fromMap(Map<String, dynamic> map) {
    return DriverModel(
      driverId: map['driver_id'] ?? '',
      driverName: map['driver_name'] ?? '',
      age: (map['age'] as num?)?.toInt() ?? 0,
      gender: map['gender'] ?? '',
      phoneNo: map['phone_no'] ?? '',
      cabNumber: map['cab_number'] ?? '',
      cabModel: map['cab_model'] ?? '',
      cabColor: map['cab_color'] ?? '',
      yearsOfExperience: (map['years_of_experience'] as num?)?.toInt() ?? 0,
      totalTrips: (map['total_trips'] as num?)?.toInt() ?? 0,
      cachedSafetyScore: (map['safety_score'] as num?)?.toDouble(),
      cachedClassification: map['classification'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'driver_id': driverId,
      'driver_name': driverName,
      'age': age,
      'gender': gender,
      'phone_no': phoneNo,
      'cab_number': cabNumber,
      'cab_model': cabModel,
      'cab_color': cabColor,
      'years_of_experience': yearsOfExperience,
      'total_trips': totalTrips,
    };
  }

  DriverModel copyWith({List<RideModel>? rides, GptAnalysisModel? gptAnalysis}) {
    return DriverModel(
      driverId: driverId,
      driverName: driverName,
      age: age,
      gender: gender,
      phoneNo: phoneNo,
      cabNumber: cabNumber,
      cabModel: cabModel,
      cabColor: cabColor,
      yearsOfExperience: yearsOfExperience,
      totalTrips: totalTrips,
      cachedSafetyScore: cachedSafetyScore,
      cachedClassification: cachedClassification,
      rides: rides ?? this.rides,
      gptAnalysis: gptAnalysis ?? this.gptAnalysis,
    );
  }

  Map<String, dynamic> toCalculationMap() {
    return {
      'driver_info': toMap(),
      'rides': rides.map((r) => r.toMap()).toList(),
      'gpt_analysis': gptAnalysis?.toMap(),
    };
  }
}

class RideModel {
  final String rideId;
  final String driverId;
  final String? reviewText;
  final double avgTripDuration;
  final double avgTripDistance;
  final double acceptanceRate;
  final double cancellationRate;
  final double onTimePickupRate;
  final double cleanlinessRating;
  final double behaviorRating;
  final double drivingSkillRating;
  final int accidentCount;
  final int speedingReports;
  final int panicButtonUsage;
  final GptAnalysisModel? gptAnalysis;

  const RideModel({
    required this.rideId,
    required this.driverId,
    this.reviewText,
    required this.avgTripDuration,
    required this.avgTripDistance,
    required this.acceptanceRate,
    required this.cancellationRate,
    required this.onTimePickupRate,
    required this.cleanlinessRating,
    required this.behaviorRating,
    required this.drivingSkillRating,
    required this.accidentCount,
    required this.speedingReports,
    required this.panicButtonUsage,
    this.gptAnalysis,
  });

  factory RideModel.fromMap(Map<String, dynamic> map) {
    return RideModel(
      rideId: map['ride_id'] ?? '',
      driverId: map['driver_id'] ?? '',
      reviewText: map['review_text'],
      avgTripDuration: (map['avg_trip_duration'] as num?)?.toDouble() ?? 0,
      avgTripDistance: (map['avg_trip_distance'] as num?)?.toDouble() ?? 0,
      acceptanceRate: (map['acceptance_rate'] as num?)?.toDouble() ?? 0,
      cancellationRate: (map['cancellation_rate'] as num?)?.toDouble() ?? 0,
      onTimePickupRate: (map['on_time_pickup_rate'] as num?)?.toDouble() ?? 0,
      cleanlinessRating: (map['cleanliness_rating'] as num?)?.toDouble() ?? 0,
      behaviorRating: (map['behavior_rating'] as num?)?.toDouble() ?? 0,
      drivingSkillRating: (map['driving_skill_rating'] as num?)?.toDouble() ?? 0,
      accidentCount: (map['accident_count'] as num?)?.toInt() ?? 0,
      speedingReports: (map['speeding_reports'] as num?)?.toInt() ?? 0,
      panicButtonUsage: (map['panic_button_usage'] as num?)?.toInt() ?? 0,
      gptAnalysis: map['gpt_analysis'] != null
          ? GptAnalysisModel.fromMap(map['gpt_analysis'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ride_id': rideId,
      'driver_id': driverId,
      'review_text': reviewText,
      'avg_trip_duration': avgTripDuration,
      'avg_trip_distance': avgTripDistance,
      'acceptance_rate': acceptanceRate,
      'cancellation_rate': cancellationRate,
      'on_time_pickup_rate': onTimePickupRate,
      'cleanliness_rating': cleanlinessRating,
      'behavior_rating': behaviorRating,
      'driving_skill_rating': drivingSkillRating,
      'accident_count': accidentCount,
      'speeding_reports': speedingReports,
      'panic_button_usage': panicButtonUsage,
      'gpt_analysis': gptAnalysis?.toMap(),
    };
  }
}

class GptAnalysisModel {
  final int highSeverity;
  final int mediumSeverity;
  final int lowSeverity;
  final String riskSummary;

  const GptAnalysisModel({
    required this.highSeverity,
    required this.mediumSeverity,
    required this.lowSeverity,
    required this.riskSummary,
  });

  factory GptAnalysisModel.fromMap(Map<String, dynamic> map) {
    return GptAnalysisModel(
      highSeverity: (map['high_severity'] as num?)?.toInt() ?? 0,
      mediumSeverity: (map['medium_severity'] as num?)?.toInt() ?? 0,
      lowSeverity: (map['low_severity'] as num?)?.toInt() ?? 0,
      riskSummary: map['risk_summary'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'high_severity': highSeverity,
      'medium_severity': mediumSeverity,
      'low_severity': lowSeverity,
      'risk_summary': riskSummary,
    };
  }
}
