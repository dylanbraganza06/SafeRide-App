const functions = require("firebase-functions");
const admin = require("firebase-admin");
const OpenAI = require("openai");
const twilio = require("twilio");
const cors = require("cors")({ origin: true });

admin.initializeApp();

// ─────────────────────────────────────────────
// CONFIG — set these in Firebase environment:
//   firebase functions:secrets:set OPENAI_API_KEY
//   firebase functions:secrets:set TWILIO_ACCOUNT_SID
//   firebase functions:secrets:set TWILIO_AUTH_TOKEN
//   firebase functions:secrets:set TWILIO_PHONE_NUMBER
// ─────────────────────────────────────────────

/**
 * Function 1: analyzeReview
 * 
 * Accepts a review_text string, sends it to OpenAI GPT,
 * and returns severity classification with risk summary.
 * 
 * Input:  { review_text: string }
 * Output: { high_severity: int, medium_severity: int, low_severity: int, risk_summary: string }
 */
exports.analyzeReview = functions
  .runWith({
    secrets: ["OPENAI_API_KEY"],
    timeoutSeconds: 60,
    memory: "256MB",
  })
  .https.onRequest((req, res) => {
    cors(req, res, async () => {
      if (req.method !== "POST") {
        return res.status(405).json({ error: "Method not allowed" });
      }

      const { review_text } = req.body;

      if (!review_text || typeof review_text !== "string") {
        return res.status(400).json({ error: "review_text is required" });
      }

      try {
        const openai = new OpenAI({
          apiKey: process.env.OPENAI_API_KEY,
        });

        const systemPrompt = `You are a safety analysis AI for a ride-sharing platform.
Analyze passenger reviews and classify the severity of safety-related keywords/phrases found.

SEVERITY DEFINITIONS:
- HIGH: Threats, assault, harassment, dangerous driving, drunk driving, weapons, criminal behavior
- MEDIUM: Speeding, reckless driving, inappropriate comments, refusal to comply with requests
- LOW: Minor complaints, mild rudeness, slight discomfort, late pickup

Respond ONLY with a valid JSON object. No markdown, no explanation:
{
  "high_severity": <number of high severity incidents found>,
  "medium_severity": <number of medium severity incidents found>,
  "low_severity": <number of low severity incidents found>,
  "risk_summary": "<one sentence summarizing the overall risk level of this review>"
}`;

        const completion = await openai.chat.completions.create({
          model: "gpt-4o-mini",
          messages: [
            { role: "system", content: systemPrompt },
            {
              role: "user",
              content: `Analyze this passenger review:\n\n"${review_text}"`,
            },
          ],
          max_tokens: 300,
          temperature: 0.1,
          response_format: { type: "json_object" },
        });

        const responseText = completion.choices[0].message.content.trim();
        const analysisResult = JSON.parse(responseText);

        // Validate and sanitize response
        const sanitized = {
          high_severity: Math.max(0, parseInt(analysisResult.high_severity) || 0),
          medium_severity: Math.max(0, parseInt(analysisResult.medium_severity) || 0),
          low_severity: Math.max(0, parseInt(analysisResult.low_severity) || 0),
          risk_summary: String(analysisResult.risk_summary || "Analysis complete").slice(0, 300),
        };

        functions.logger.info("Review analyzed successfully", {
          high: sanitized.high_severity,
          medium: sanitized.medium_severity,
          low: sanitized.low_severity,
        });

        return res.status(200).json(sanitized);
      } catch (error) {
        functions.logger.error("analyzeReview error:", error);

        // Return safe default if OpenAI fails
        return res.status(200).json({
          high_severity: 0,
          medium_severity: 0,
          low_severity: 0,
          risk_summary: "Analysis could not be completed at this time.",
        });
      }
    });
  });

/**
 * Function 2: sendSOS
 * 
 * Accepts location + passenger + driver info,
 * sends an emergency SMS via Twilio to the emergency contact.
 * 
 * Input:
 * {
 *   latitude: number,
 *   longitude: number,
 *   passenger_name: string,
 *   cab_number: string,
 *   driver_name: string,
 *   emergency_contact_number: string,
 *   emergency_contact_name: string
 * }
 * 
 * Output: { success: boolean, message_sid?: string }
 */
exports.sendSOS = functions
  .runWith({
    secrets: ["TWILIO_ACCOUNT_SID", "TWILIO_AUTH_TOKEN", "TWILIO_PHONE_NUMBER"],
    timeoutSeconds: 30,
    memory: "128MB",
  })
  .https.onRequest((req, res) => {
    cors(req, res, async () => {
      if (req.method !== "POST") {
        return res.status(405).json({ error: "Method not allowed" });
      }

      const {
        latitude,
        longitude,
        passenger_name,
        cab_number,
        driver_name,
        emergency_contact_number,
        emergency_contact_name,
      } = req.body;

      // Validate required fields
      if (!latitude || !longitude || !passenger_name || !emergency_contact_number) {
        return res.status(400).json({
          error: "Missing required fields: latitude, longitude, passenger_name, emergency_contact_number",
        });
      }

      try {
        const accountSid = process.env.TWILIO_ACCOUNT_SID;
        const authToken = process.env.TWILIO_AUTH_TOKEN;
        const twilioPhone = process.env.TWILIO_PHONE_NUMBER;

        const client = twilio(accountSid, authToken);

        const mapsUrl = `https://maps.google.com/?q=${latitude},${longitude}`;
        const timestamp = new Date().toLocaleString("en-IN", {
          timeZone: "Asia/Kolkata",
          hour12: true,
        });

        const smsBody = [
          "🚨 EMERGENCY ALERT 🚨",
          "",
          `Passenger: ${passenger_name}`,
          `Cab Number: ${cab_number || "Unknown"}`,
          `Driver: ${driver_name || "Unknown"}`,
          `Time: ${timestamp}`,
          "",
          "📍 Live Location:",
          mapsUrl,
          "",
          "Please call them immediately and contact emergency services if needed.",
          "",
          "Sent via SafeRide AI Safety System",
        ].join("\n");

        const message = await client.messages.create({
          body: smsBody,
          from: twilioPhone,
          to: emergency_contact_number,
        });

        functions.logger.info("SOS SMS sent", {
          messageSid: message.sid,
          to: emergency_contact_number,
          passenger: passenger_name,
          cabNumber: cab_number,
        });

        // Log SOS event to Firestore
        await admin.firestore().collection("sos_logs").add({
          timestamp: admin.firestore.FieldValue.serverTimestamp(),
          passenger_name,
          cab_number: cab_number || null,
          driver_name: driver_name || null,
          latitude,
          longitude,
          emergency_contact_number,
          message_sid: message.sid,
          status: "sent",
        });

        return res.status(200).json({
          success: true,
          message_sid: message.sid,
        });
      } catch (error) {
        functions.logger.error("sendSOS error:", error);

        // Log failed SOS attempt
        try {
          await admin.firestore().collection("sos_logs").add({
            timestamp: admin.firestore.FieldValue.serverTimestamp(),
            passenger_name,
            cab_number: cab_number || null,
            latitude,
            longitude,
            emergency_contact_number,
            status: "failed",
            error: error.message,
          });
        } catch (logErr) {
          functions.logger.error("Failed to log SOS error:", logErr);
        }

        return res.status(500).json({
          success: false,
          error: "Failed to send SOS alert. Please call emergency services directly.",
        });
      }
    });
  });

/**
 * Firestore Trigger: Auto-update driver safety score when new ride is added
 * This runs whenever a ride document is created/updated under a driver
 */
exports.recalculateSafetyScore = functions.firestore
  .document("drivers/{driverId}/rides/{rideId}")
  .onWrite(async (change, context) => {
    const { driverId } = context.params;

    try {
      // Get all rides for this driver
      const ridesSnapshot = await admin.firestore()
        .collection("drivers")
        .doc(driverId)
        .collection("rides")
        .get();

      const rides = ridesSnapshot.docs.map((doc) => doc.data());

      if (rides.length === 0) return null;

      // Get driver info
      const driverDoc = await admin.firestore()
        .collection("drivers")
        .doc(driverId)
        .get();

      if (!driverDoc.exists) return null;

      const driverInfo = driverDoc.data();
      const n = rides.length;

      // Calculate averages
      const avgSkill = rides.reduce((s, r) => s + (r.driving_skill_rating || 0), 0) / n;
      const avgBehavior = rides.reduce((s, r) => s + (r.behavior_rating || 0), 0) / n;
      const avgCleanliness = rides.reduce((s, r) => s + (r.cleanliness_rating || 0), 0) / n;

      // DPS
      const dps = (0.4 * avgSkill + 0.35 * avgBehavior + 0.25 * avgCleanliness) * 20;
      // CSI
      const csi = ((avgSkill + avgBehavior + avgCleanliness) / 3) * 20;

      // Operational stats
      const avgOnTime = rides.reduce((s, r) => s + (r.on_time_pickup_rate || 0), 0) / n;
      const avgAcceptance = rides.reduce((s, r) => s + (r.acceptance_rate || 0), 0) / n;
      const avgCancellation = rides.reduce((s, r) => s + (r.cancellation_rate || 0), 0) / n;

      const normOnTime = avgOnTime > 5 ? avgOnTime / 20 : avgOnTime;
      const normAcceptance = avgAcceptance > 5 ? avgAcceptance / 20 : avgAcceptance;
      const normCancellation = avgCancellation > 5 ? avgCancellation / 20 : avgCancellation;

      const ods = (0.5 * normOnTime + 0.3 * normAcceptance - 0.2 * normCancellation) * 20;

      // Incident rates
      const totalTrips = driverInfo.total_trips || n;
      const totalAccidents = rides.reduce((s, r) => s + (r.accident_count || 0), 0);
      const totalSpeeding = rides.reduce((s, r) => s + (r.speeding_reports || 0), 0);
      const totalPanic = rides.reduce((s, r) => s + (r.panic_button_usage || 0), 0);

      const accRate = totalAccidents / totalTrips;
      const speedRate = totalSpeeding / totalTrips;
      const panicRate = totalPanic / totalTrips;

      const incidentRisk = 40 * Math.log(1 + accRate) +
        25 * Math.log(1 + speedRate) +
        15 * Math.log(1 + panicRate);

      // GPT severity scores from rides
      const totalHigh = rides.reduce((s, r) => s + ((r.gpt_analysis && r.gpt_analysis.high_severity) || 0), 0);
      const totalMedium = rides.reduce((s, r) => s + ((r.gpt_analysis && r.gpt_analysis.medium_severity) || 0), 0);
      const totalLow = rides.reduce((s, r) => s + ((r.gpt_analysis && r.gpt_analysis.low_severity) || 0), 0);

      const reviewRiskScore = 5 * totalHigh + 3 * totalMedium + 1 * totalLow;
      const keywordRiskRate = reviewRiskScore / (n * 9 + 1);
      const keywordRiskIndex = Math.min(keywordRiskRate * 5, 1) * 100;

      const totalRisk = incidentRisk + 0.4 * keywordRiskIndex;

      const yearsExp = driverInfo.years_of_experience || 0;
      const experienceBonus = 2 * Math.log(1 + yearsExp);

      let finalScore = 0.30 * dps + 0.20 * csi + 0.15 * ods -
        0.30 * totalRisk + experienceBonus;

      finalScore = Math.max(0, Math.min(100, finalScore));

      let classification;
      if (finalScore >= 80) classification = "Excellent";
      else if (finalScore >= 65) classification = "Good";
      else if (finalScore >= 40) classification = "Moderate";
      else classification = "Risky";

      // Update driver document (only Cloud Functions can write safety_score)
      await admin.firestore()
        .collection("drivers")
        .doc(driverId)
        .update({
          safety_score: Math.round(finalScore * 10) / 10,
          classification,
          score_updated_at: admin.firestore.FieldValue.serverTimestamp(),
          total_rides_analyzed: n,
        });

      functions.logger.info(`Updated safety score for driver ${driverId}`, {
        score: finalScore,
        classification,
      });

      return null;
    } catch (error) {
      functions.logger.error(`Error recalculating score for ${driverId}:`, error);
      return null;
    }
  });
