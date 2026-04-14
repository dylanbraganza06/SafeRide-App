#!/usr/bin/env node
/**
 * SafeRide — Firestore Data Seeder
 * 
 * Seeds the safedriver_balanced_100_drivers JSON data into Firestore.
 * 
 * Usage:
 *   1. Place this file in your project root
 *   2. Set GOOGLE_APPLICATION_CREDENTIALS env variable to your service account JSON
 *   3. Run: node seed_firestore.js <path-to-json-file> <project-id>
 * 
 * Example:
 *   GOOGLE_APPLICATION_CREDENTIALS=./serviceAccount.json \
 *   node seed_firestore.js safedriver_balanced_100_drivers_500_plus_rides_long_reviews.json my-firebase-project
 */

const admin = require("firebase-admin");
const fs = require("fs");
const path = require("path");

const jsonFile = process.argv[2];
const projectId = process.argv[3];

if (!jsonFile || !projectId) {
  console.error("Usage: node seed_firestore.js <json-file> <project-id>");
  process.exit(1);
}

// Initialize Firebase Admin
admin.initializeApp({
  credential: admin.credential.applicationDefault(),
  projectId,
});

const db = admin.firestore();

async function seedData() {
  console.log("📦 Loading JSON data...");
  const rawData = fs.readFileSync(path.resolve(jsonFile), "utf-8");
  const data = JSON.parse(rawData);

  const { drivers, rides } = data;

  console.log(`📊 Found ${drivers.length} drivers and ${rides.length} rides`);

  // ── Seed Drivers ────────────────────────────────────────────
  console.log("\n🚗 Seeding drivers...");
  let driverCount = 0;

  for (let i = 0; i < drivers.length; i += 20) {
    const batch = db.batch();
    const chunk = drivers.slice(i, i + 20);

    for (const driver of chunk) {
      const ref = db.collection("drivers").doc(driver.driver_id);
      batch.set(ref, {
        driver_id: driver.driver_id,
        driver_name: driver.driver_name,
        age: driver.age,
        gender: driver.gender,
        phone_no: driver.phone_no,
        cab_number: driver.cab_number.toUpperCase(),
        cab_model: driver.cab_model,
        cab_color: driver.cab_color,
        years_of_experience: driver.years_of_experience,
        total_trips: driver.total_trips,
        created_at: admin.firestore.FieldValue.serverTimestamp(),
      });
      driverCount++;
    }

    await batch.commit();
    process.stdout.write(`\r  ✓ ${driverCount}/${drivers.length} drivers seeded`);
  }

  console.log(`\n✅ ${driverCount} drivers seeded`);

  // ── Seed Rides ──────────────────────────────────────────────
  console.log("\n🛣️  Seeding rides...");
  let rideCount = 0;

  for (let i = 0; i < rides.length; i += 400) {
    const batch = db.batch();
    const chunk = rides.slice(i, i + 400);

    for (const ride of chunk) {
      const ref = db
        .collection("drivers")
        .doc(ride.driver_id)
        .collection("rides")
        .doc(ride.ride_id);

      batch.set(ref, {
        ride_id: ride.ride_id,
        driver_id: ride.driver_id,
        review_text: ride.review_text || null,
        avg_trip_duration: ride.avg_trip_duration || 0,
        avg_trip_distance: ride.avg_trip_distance || 0,
        acceptance_rate: ride.acceptance_rate || 0,
        cancellation_rate: ride.cancellation_rate || 0,
        on_time_pickup_rate: ride.on_time_pickup_rate || 0,
        cleanliness_rating: ride.cleanliness_rating || 0,
        behavior_rating: ride.behavior_rating || 0,
        driving_skill_rating: ride.driving_skill_rating || 0,
        accident_count: ride.accident_count || 0,
        speeding_reports: ride.speeding_reports || 0,
        panic_button_usage: ride.panic_button_usage || 0,
        gpt_analysis: null,
        created_at: admin.firestore.FieldValue.serverTimestamp(),
      });
      rideCount++;
    }

    await batch.commit();
    process.stdout.write(`\r  ✓ ${rideCount}/${rides.length} rides seeded`);
  }

  console.log(`\n✅ ${rideCount} rides seeded`);
  console.log("\n🎉 Seeding complete! The recalculateSafetyScore Cloud Function will auto-compute scores.");
  console.log("\nNote: If triggers don't fire for existing data, run:");
  console.log("  node trigger_score_recalculation.js <project-id>");
}

seedData().catch((err) => {
  console.error("\n❌ Seeding failed:", err);
  process.exit(1);
});
