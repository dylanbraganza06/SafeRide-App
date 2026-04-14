import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/driver_model.dart';
import '../models/user_model.dart';

class CloudFunctionsDataSource {
  static const String _openAiApiKey ='YOUR_API_KEY';
  static const String _twilioAccountSid = 'YOUR_API_KEY';
  static const String _twilioAuthToken  = 'YOUR_API_KEY';
  static const String _twilioFromNumber ='YOUR_API_KEY'; 


  // ──────────────────────────────────────────────────────────
  // ANALYSE ALL REVIEWS FOR A DRIVER (called on Check Driver)
  // Sends all review texts together in a single GPT call so
  // the model sees the full pattern across every ride.
  // ──────────────────────────────────────────────────────────
  Future<GptAnalysisModel> analyzeAllReviews(List<String> reviews) async {
    // Filter empty reviews
    final nonEmpty = reviews.where((r) => r.trim().isNotEmpty).toList();

    if (nonEmpty.isEmpty) {
      return _defaultAnalysis('No reviews available for this driver.');
    }

    // Number each review so GPT can reference them clearly
    final numbered = nonEmpty
        .asMap()
        .entries
        .map((e) => '${e.key + 1}. "${e.value.trim()}"')
        .join('\n');

    try {
      final response = await http.post(
        Uri.parse('https://api.openai.com/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_openAiApiKey',
        },
        body: jsonEncode({
          'model': 'gpt-4o-mini',
          'max_tokens': 400,
          'temperature': 0.1,
          'response_format': {'type': 'json_object'},
          'messages': [
            {
              'role': 'system',
              'content': '''You are a safety analysis AI for a ride-sharing platform.
You will receive multiple passenger reviews for the SAME driver.
Analyse ALL reviews together and count total severity incidents across all reviews.

SEVERITY DEFINITIONS:
- HIGH (score 5 each): Physical threats, assault, harassment, dangerous driving, drunk driving, weapons, stalking
- MEDIUM (score 3 each): Speeding, reckless overtaking, inappropriate comments, ignoring traffic rules
- LOW (score 1 each): Minor rudeness, slight discomfort, mild complaints, late arrival

COUNT each safety-related incident across ALL reviews combined.
Provide a brief overall risk summary for this driver.

Respond ONLY with valid JSON — no extra text:
{"high_severity": <int>, "medium_severity": <int>, "low_severity": <int>, "risk_summary": "<2 sentence summary>"}''',
            },
            {
              'role': 'user',
              'content':
                  'Analyse these ${nonEmpty.length} passenger reviews for the same driver:\n\n$numbered',
            },
          ],
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final body    = jsonDecode(response.body);
        final content = body['choices'][0]['message']['content'] as String;
        final parsed  = jsonDecode(content);
        return GptAnalysisModel(
          highSeverity:   (parsed['high_severity']   as num?)?.toInt() ?? 0,
          mediumSeverity: (parsed['medium_severity'] as num?)?.toInt() ?? 0,
          lowSeverity:    (parsed['low_severity']    as num?)?.toInt() ?? 0,
          riskSummary:
              parsed['risk_summary']?.toString() ?? 'Analysis complete.',
        );
      } else {
        return _defaultAnalysis('GPT API error: ${response.statusCode}');
      }
    } catch (e) {
      return _defaultAnalysis('Analysis unavailable: $e');
    }
  }

  Future<GptAnalysisModel> analyzeReview(String reviewText) async {
    return analyzeAllReviews([reviewText]);
  }

  // ── Twilio SOS SMS ─────────────────────────────────────────
  Future<bool> sendSOS({
    required double latitude,
    required double longitude,
    required UserModel user,
    required DriverModel driver,
  }) async {
    try {
      final mapsUrl = 'https://maps.google.com/?q=$latitude,$longitude';
      final smsBody =
        'EMERGENCY ALERT\n'
        '${user.name} has triggered an SOS alert.\n'
        'Cab: ${driver.cabNumber}\n'
        'Driver: ${driver.driverName}\n'
        'Location: $mapsUrl\n'
        'Please respond immediately.';

      final credentials =
          base64Encode(utf8.encode('$_twilioAccountSid:$_twilioAuthToken'));

      final response = await http.post(
        Uri.parse(
          'https://api.twilio.com/2010-04-01/Accounts/$_twilioAccountSid/Messages.json',
        ),
        headers: {
          'Authorization': 'Basic $credentials',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'From': _twilioFromNumber,
          'To':   user.emergencyContactNumber,
          'Body': smsBody,
        },
      ).timeout(const Duration(seconds: 15));

      return response.statusCode == 201;
    } catch (e) {
      throw Exception('SOS SMS failed: $e');
    }
  }

  GptAnalysisModel _defaultAnalysis([String? reason]) => GptAnalysisModel(
        highSeverity:   0,
        mediumSeverity: 0,
        lowSeverity:    0,
        riskSummary:
            reason ?? 'Analysis unavailable at this time.',
      );
}