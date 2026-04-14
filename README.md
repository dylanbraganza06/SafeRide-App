# 🛡️ SafeRide — AI-Powered Driver Safety & Emergency Alert System

> **Know who's driving you before you get in.**

SafeRide is a full-stack Android application built with Flutter and Firebase that enables passengers to assess a cab driver's safety score using AI-powered analysis of ride history, incident records, and passenger reviews — before boarding the vehicle.

---

## 📱 App Flow

```
Login / Register
      ↓
Home Screen (Profile Avatar + Check Driver)
      ↓
Enter Cab Number
      ↓
AI Analysis (GPT fetches + analyses all reviews)
      ↓
Driver Risk Screen (Full Score Breakdown)
      ↓
Continue Ride → SOS Screen
      ↓
Complete Ride → Feedback Form
      ↓
Back to Home
```

---

## ✨ Features

- 🔍 **Driver Safety Check** — Enter any cab number to instantly retrieve an AI-computed safety score
- 🤖 **GPT-4o-mini Review Analysis** — All passenger reviews analysed together in one API call for aggregate severity classification
- 📊 **Multi-Parameter Scoring** — Safety score calculated across 6 weighted components: DPS, CSI, ODS, Incident Risk, Review Risk, and Experience Bonus
- 🚨 **Real-Time SOS Alert** — Hold the SOS button 3 seconds to send a GPS-linked emergency SMS to your emergency contact via Twilio
- 👤 **Account Management** — Update profile name and emergency contact details
- 📝 **Post-Ride Feedback** — Submit ratings and reviews that feed back into the scoring system
- 🔐 **Secure Authentication** — Firebase Auth with email/password login and registration

---

## 🛠️ Tech Stack

| Layer | Technology |
|-------|-----------|
| Frontend | Flutter (Dart) |
| State Management | Riverpod |
| Authentication | Firebase Auth |
| Database | Cloud Firestore |
| AI Analysis | OpenAI GPT-4o-mini API |
| Emergency SMS | Twilio SMS REST API |
| Location | Geolocator (GPS) |
---

## 🏗️ Project Structure

```
lib/
├── core/
│   ├── constants/
│   │   └── app_constants.dart              # Formula weights, thresholds, collection names
│   ├── theme/
│   │   └── app_theme.dart                  # Material 3 theme, colors
│   └── utils/
│       ├── safety_calculator.dart          # All scoring formulas
│       └── validators.dart                 # Form validation helpers
│
├── data/
│   ├── datasources/
│   │   └── cloud_functions_datasource.dart # OpenAI + Twilio direct API calls
│   ├── models/
│   │   ├── driver_model.dart               # DriverModel, RideModel, GptAnalysisModel
│   │   ├── safety_score_model.dart         # Computed score holder
│   │   └── user_model.dart                 # User profile model
│   └── repositories/
│       ├── auth_repository.dart            # Firebase Auth operations
│       └── driver_repository.dart          # Firestore driver/ride operations
│
├── presentation/
│   ├── providers/
│   │   ├── auth_provider.dart              # Login/register/logout state
│   │   ├── driver_provider.dart            # Driver search + GPT + score state
│   │   └── sos_provider.dart               # SOS trigger + location state
│   ├── screens/
│   │   ├── auth/
│   │   │   ├── login_screen.dart
│   │   │   └── register_screen.dart
│   │   ├── home/
│   │   │   └── home_screen.dart
│   │   ├── driver/
│   │   │   ├── driver_check_screen.dart
│   │   │   └── driver_risk_screen.dart
│   │   ├── sos/
│   │   │   └── sos_screen.dart
│   │   ├── feedback/
│   │   │   └── feedback_screen.dart
│   │   └── account/
│   │       ├── account_screen.dart
│   │       ├── update_profile_screen.dart
│   │       └── update_emergency_contact_screen.dart
│   └── widgets/
│       ├── app_text_field.dart
│       └── primary_button.dart
│
└── main.dart                               # App entry point + route configuration
```


## 🔢 Safety Scoring System

The safety score is computed entirely client-side using mathematical formulas across 6 components.

### Input Parameters (collected per ride)

| Parameter | Description | Scale |
|-----------|-------------|-------|
| `driving_skill_rating` | Vehicle handling ability | 1 – 5 |
| `behavior_rating` | Attitude and conduct with passenger | 1 – 5 |
| `cleanliness_rating` | Cab cleanliness | 1 – 5 |
| `on_time_pickup_rate` | Punctuality of arrival | 1 – 5 |
| `acceptance_rate` | Frequency of accepting ride requests | 1 – 5 |
| `cancellation_rate` | Frequency of cancelling rides (lower = better) | 1 – 5 |
| `accident_count` | Accidents reported in that ride | Count |
| `speeding_reports` | Speeding incidents reported | Count |
| `panic_button_usage` | Panic button presses | Count |
| `years_of_experience` | Total professional driving years (driver-level) | Years |

---

### Formula 1 — DPS (Driver Performance Score)

Weighted average of the three rating dimensions, scaled to 100.

```
DPS = (0.40 × AvgSkill + 0.35 × AvgBehavior + 0.25 × AvgCleanliness) × 20
```

Skill is weighted highest as driving ability is the most critical safety factor.

---

### Formula 2 — CSI (Customer Satisfaction Index)

Simple equal-weight average of all three ratings.

```
CSI = ((AvgSkill + AvgBehavior + AvgCleanliness) / 3) × 20
```

---

### Formula 3 — ODS (Operational Dependability Score)

Measures reliability and professionalism in operations.

```
ODS = (0.45 × NormOnTime + 0.35 × NormAcceptance − 0.10 × NormCancellation) × 100

where NormX = RawValue / 5   (normalises 1–5 scale to 0–1)
```

---

### Formula 4 — Incident Risk

Logarithmic risk scoring so that single outlier incidents do not unfairly dominate the score.

```
AccRate   = Total Accidents  / Total Trips
SpeedRate = Total Speeding   / Total Trips
PanicRate = Total Panic Uses / Total Trips

IncidentRisk = 25 × ln(1 + AccRate)
             + 18 × ln(1 + SpeedRate)
             + 10 × ln(1 + PanicRate)
```

Logarithm is used so one accident does not make a driver 10× worse than zero accidents — it softens extreme outliers.

---

### Formula 5 — Review Risk (GPT-Powered)

GPT-4o-mini analyses all passenger reviews together and returns aggregate severity counts.

```
ReviewRiskScore  = (5 × HighSeverity) + (3 × MediumSeverity) + (1 × LowSeverity)
KeywordRiskRate  = ReviewRiskScore / TotalRides
KeywordRiskIndex = min(KeywordRiskRate × 5, 100)

TotalRisk = IncidentRisk + (0.25 × KeywordRiskIndex)
```

**GPT Severity Levels:**
- **High (×5)** — Threats, assault, harassment, dangerous driving, weapons
- **Medium (×3)** — Speeding, reckless overtaking, inappropriate behaviour
- **Low (×1)** — Minor rudeness, mild complaints, slight discomfort

---

### Formula 6 — Experience Bonus

Logarithmic bonus that rewards experience but plateaus to prevent unfair advantage.

ExperienceBonus = 3 × ln(1 + YearsOfExperience)

### Final Score

```
FinalScore = (0.35 × DPS)
           + (0.25 × CSI)
           + (0.20 × ODS)
           − (0.20 × TotalRisk)
           + ExperienceBonus

Clamped between 0 and 100.
```

---

### Score Classification

| Score Range | Classification | Meaning |
|-------------|---------------|---------|
| 80 – 100 | 🟢 Excellent | Highly safe, strongly recommended |
| 70 – 79 | 🔵 Good | Generally safe |
| 50 – 69 | 🟠 Moderate | Use with caution |
| Below 50 | 🔴 Risky | Not recommended |

---

## 🔥 Firebase Firestore Structure

```
Firestore
│
├── users/
│   └── {userId}/
│       ├── name
│       ├── email
│       ├── emergency_contact_name
│       ├── emergency_contact_number
│       └── created_at
│
└── drivers/
    └── {driverId}/
        ├── driver_id
        ├── driver_name
        ├── cab_number
        ├── cab_model
        ├── cab_color
        ├── gender
        ├── years_of_experience
        ├── total_trips
        └── rides/                    ← subcollection
            └── {rideId}/
                ├── driving_skill_rating
                ├── behavior_rating
                ├── cleanliness_rating
                ├── on_time_pickup_rate
                ├── acceptance_rate
                ├── cancellation_rate
                ├── accident_count
                ├── speeding_reports
                ├── panic_button_usage
                ├── review_text
                └── gpt_analysis/
                    ├── high_severity
                    ├── medium_severity
                    ├── low_severity
                    └── risk_summary
```

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.x or higher
- Android Studio with emulator (API 33+)
- Firebase project (Spark plan — free, no credit card needed)
- OpenAI API key (free $5 credit on signup at platform.openai.com)
- Twilio account (free trial at twilio.com)

### Setup Steps

**1. Clone the repository**
```bash
git clone https://github.com/yourusername/saferide.git
cd saferide
```

**2. Install dependencies**
```bash
flutter pub get
```

**3. Firebase setup**
- Create a Firebase project at console.firebase.google.com
- Enable Email/Password Authentication
- Create Firestore database in production mode
- Register Android app with package name: `com.saferide.saferide`
- Download `google-services.json` → place in `android/app/`
- Run FlutterFire CLI:
```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

**4. Add API keys**

Open `lib/data/datasources/cloud_functions_datasource.dart`:
```dart
static const String _openAiApiKey      = 'YOUR_OPENAI_API_KEY';
static const String _twilioAccountSid  = 'YOUR_TWILIO_ACCOUNT_SID';
static const String _twilioAuthToken   = 'YOUR_TWILIO_AUTH_TOKEN';
static const String _twilioFromNumber  = 'YOUR_TWILIO_PHONE_NUMBER'; // e.g. +15551234567
```

**5. Seed the Firestore database**
```bash
npm install firebase-admin
export GOOGLE_APPLICATION_CREDENTIALS=./serviceAccount.json
node seed_firestore.js
```

**6. Deploy Firestore security rules**
```bash
firebase deploy --only firestore:rules
```

**7. Run the app**
```bash
flutter run
```

---

## 🔑 Named Routes

| Route | Screen |
|-------|--------|
| `/` | Auth wrapper (auto-redirects based on login state) |
| `/login` | Login screen |
| `/register` | Register screen |
| `/home` | Home screen |
| `/driver-check` | Driver cab number entry |
| `/driver-risk` | Driver score + breakdown |
| `/sos` | SOS emergency screen |
| `/feedback` | Post-ride feedback form |
| `/account` | Account settings |
| `/update-profile` | Update display name |
| `/update-emergency` | Update emergency contact |

---

## 💰 Cost Breakdown

| Service | Plan | Cost |
|---------|------|------|
| Firebase (Auth + Firestore) | Spark (free) | $0 |
| OpenAI GPT-4o-mini | Pay-as-you-go | ~$0.0001 per analysis ($5 free credit on signup) |
| Twilio SMS | Free trial | $0 (verified numbers only) |
| **Total for demo / college project** | | **$0** |

---

## 🏛️ Architecture

The project follows **Clean Architecture** with three distinct layers ensuring complete separation of concerns:

```
┌─────────────────────────────────────────┐
│         PRESENTATION LAYER              │
│   Screens + Riverpod Providers          │
│   (UI only — knows nothing about DB)    │
└──────────────────┬──────────────────────┘
                   │
┌──────────────────▼──────────────────────┐
│           DATA LAYER                    │
│   Repositories + DataSources + Models   │
│   (Firestore, OpenAI, Twilio)           │
└──────────────────┬──────────────────────┘
                   │
┌──────────────────▼──────────────────────┐
│           CORE LAYER                    │
│   Utils + Constants + Theme             │
│   (Formulas, Validators, Colors)        │
└─────────────────────────────────────────┘
```

---

## 📦 Key Dependencies

```yaml
dependencies:
  flutter_riverpod:        # State management
  firebase_core:           # Firebase initialization
  firebase_auth:           # Authentication
  cloud_firestore:         # Database
  http:                    # OpenAI + Twilio API calls
  geolocator:              # GPS location for SOS
  flutter_animate:         # Animations
  fl_chart:                # Radar chart on risk screen
```

---

