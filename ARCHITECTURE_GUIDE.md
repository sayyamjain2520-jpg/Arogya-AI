# ArogyaAI v2.0 — Complete Architecture & Implementation Guide

## 🏗️ What Changed From v1 to v2

### v1 Problems (Your Original App)
- ❌ No login — anyone could see everything
- ❌ Single flat UI — not role-aware
- ❌ Dark theme — hard to read on low-end screens in sunlight
- ❌ All features crammed into one dashboard — confusing for rural users
- ❌ No data security model — no concept of who sees what

### v2 Fixes
- ✅ **3 separate logins** with OTP (Patient / ASHA / Admin)
- ✅ **Role-based navigation** — different screens per role
- ✅ **Warm light theme** — better contrast for rural India
- ✅ **Big icons + Hindi labels** — works for low-literacy users
- ✅ **Blockchain data architecture** — role-filtered data access

---

## 👥 Login Types — Who Should Have What

```
┌─────────────────────────────────────────────────────────────────┐
│                    3 LOGIN TYPES                                │
├──────────────┬────────────────────────┬────────────────────────┤
│  🙏 Patient  │    👩‍⚕️ ASHA Worker      │   🏥 PHC Admin/Doctor  │
├──────────────┼────────────────────────┼────────────────────────┤
│ Phone OTP    │ Phone OTP + ASHA ID    │ Phone OTP + Staff ID   │
├──────────────┼────────────────────────┼────────────────────────┤
│ My diagnosis │ All patient records    │ Everything             │
│ My medicines │ AI diagnosis support   │ Blockchain audit       │
│ Find hospital│ Village reports        │ Outbreak alerts        │
│ Video doctor │ Vaccination tracking   │ ASHA management        │
│ My SOS       │ Urgency scores         │ District analytics     │
│ My records   │ Follow-up alerts       │ HMIS export            │
└──────────────┴────────────────────────┴────────────────────────┘
```

**Why these 3 and not more?**
- **Patient** = the beneficiary. Keep it simple: diagnose, find help, medicine reminders.
- **ASHA Worker** = the front-line health worker. They need more clinical detail.
- **PHC Admin** = block/district-level supervisor. Full data access for management.

You could add a **4th role: Doctor** (for telemedicine doctors) but keep it merged with Admin for now.

---

## 🔗 Blockchain Architecture

### How It Works (Simple Explanation)

Every time a health record is created, it gets:
1. A unique ID
2. A hash of its own content (like a fingerprint)
3. The previous record's hash (chain linking)

If anyone tampers with a record, its hash changes — and the chain breaks. This makes data **tamper-proof**.

```
Block #1               Block #2               Block #3
┌─────────────┐        ┌─────────────┐        ┌─────────────┐
│ Hash: 0000ab│──prev─▶│ Hash: 1f2e9d│──prev─▶│ Hash: 8bc12e│
│ Patient: P1 │        │ Patient: P1 │        │ Patient: P2 │
│ Type: diag  │        │ Type: vital │        │ Type: diag  │
│ By: ASHA A1 │        │ By: ASHA A1 │        │ By: ASHA A1 │
└─────────────┘        └─────────────┘        └─────────────┘
```

### Role-Filtered Data Access

The **same blockchain record** shows different fields to different roles:

```dart
// Patient sees:
{ condition, advice, medicines, followUp }

// ASHA Worker sees:
{ condition, confidence, severity, advice, medicines, vitals, followUp, notes }

// Admin sees:
{ ...everything including financial, admin, full audit trail }
```

This is implemented in `BlockchainRecord.filterForRole()` in `models/models.dart`.

---

## 📱 Rural India UI Design Decisions

### Why Light Theme?
- Low-end phones (Redmi, Samsung J-series) have poor screens
- Bright sunlight — outdoor use is common in villages
- Dark text on light background has highest readability

### Why Hindi + English Labels?
- Rural ASHA workers may have limited English
- But English tech terms are familiar (OTP, SOS, GPS)
- Dual labels reduce confusion without being condescending

### Why Big Tap Targets (56dp+)?
- Many rural users are older (ASHA workers 35-55)
- Cracked/dirty screen protectors reduce touch accuracy
- Low literacy → icon-first navigation

### Font Size Strategy
- Body text minimum: 13sp
- Important text (diagnoses, medicines): 14-16sp
- Critical warnings: 18-22sp bold
- **Never go below 12sp for anything visible**

### Connectivity-First Design
- Every screen works offline (shows cached data)
- Offline indicator in top bar
- "Will sync when connected" messages for uploads

---

## 🔧 Integration Checklist

### To Make This Production-Ready

#### 1. Firebase Setup
```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure Firebase
flutterfire configure
```

Add to `lib/main.dart`:
```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

#### 2. Gemini API Key
In `lib/services/gemini_service.dart`:
```dart
static const String _apiKey = 'YOUR_KEY_FROM_AISTUDIO_GOOGLE_COM';
```

Get key free from: https://aistudio.google.com

#### 3. Google Maps Key
In `android/app/src/main/AndroidManifest.xml`:
```xml
<meta-data
  android:name="com.google.android.geo.API_KEY"
  android:value="YOUR_MAPS_KEY"/>
```

#### 4. OTP Integration
Replace the demo OTP (accepts any 6 digits) with Firebase Auth:
```dart
// In login_screen.dart _sendOtp():
await FirebaseAuth.instance.verifyPhoneNumber(
  phoneNumber: '+91${_phoneCtrl.text}',
  verificationCompleted: (cred) => _signIn(cred),
  verificationFailed: (e) => setState(() => _error = e.message),
  codeSent: (id, _) { _verificationId = id; setState(() => _otpSent = true); },
  codeAutoRetrievalTimeout: (_) {},
);
```

#### 5. ASHA ID Verification
```dart
// Verify ASHA ID against Firestore employee database
final doc = await FirebaseFirestore.instance
  .collection('employees')
  .doc(_idCtrl.text)
  .get();
if (!doc.exists) throw 'Invalid ASHA ID';
```

#### 6. Blockchain on Firebase
Replace in-memory chain with Firestore:
```dart
// Add record to Firestore immutable collection
await FirebaseFirestore.instance
  .collection('blockchain_records')
  .add(record.toJson());
```

Use Firestore Security Rules to make records immutable:
```javascript
match /blockchain_records/{id} {
  allow create: if request.auth != null;
  allow read: if request.auth != null;
  allow update, delete: never; // IMMUTABLE
}
```

---

## 📂 File Structure

```
lib/
├── main.dart                      # App entry + Provider setup
├── models/
│   └── models.dart                # AppUser, BlockchainRecord, DiagnosisResult, AppState
├── theme/
│   └── app_theme.dart             # Colors, gradients, ThemeData
├── services/
│   └── gemini_service.dart        # Gemini API calls (port from v1)
├── screens/
│   ├── splash_screen.dart         # Splash + Onboarding (in same file)
│   ├── onboarding_screen.dart     # Re-export
│   ├── login_screen.dart          # RoleSelectionScreen + LoginScreen
│   ├── main_shell.dart            # Role-based navigation shell
│   ├── patient/
│   │   ├── patient_home.dart      # Big icons, simple for rural patients
│   │   ├── diagnosis_screen.dart  # Shared diagnosis (role-aware output)
│   │   ├── reminders_screen.dart  # Medicine reminders
│   │   ├── health_records_screen.dart
│   │   └── sos_screen.dart
│   ├── asha/
│   │   ├── asha_home.dart         # Worker dashboard
│   │   ├── patient_list_screen.dart
│   │   └── village_report_screen.dart
│   ├── admin/
│   │   ├── admin_home.dart        # Full analytics
│   │   ├── analytics_screen.dart
│   │   └── blockchain_screen.dart # Hash chain visualization
│   └── shared/
│       ├── maps_screen.dart
│       ├── telemedicine_screen.dart
│       ├── profile_screen.dart
│       └── stub_screens.dart      # Placeholders for unbuilt screens
```

---

## 🚀 Quick Start

```bash
# 1. Copy this folder and your existing Flutter project structure
# 2. Install deps
flutter pub get

# 3. Add google-services.json from Firebase console to android/app/

# 4. Set your Gemini API key in gemini_service.dart

# 5. Run
flutter run

# Demo credentials (no real auth in demo mode):
# Patient: any 10-digit number, any 6-digit OTP
# ASHA: any 10-digit number, any ASHA ID, any 6-digit OTP
# Admin: any 10-digit number, any Staff ID, any 6-digit OTP
```

---

## 🎯 Deployment Readiness Checklist

- [ ] Firebase project created & configured
- [ ] Gemini API key set
- [ ] Google Maps API key set
- [ ] Firebase Auth (phone OTP) enabled
- [ ] ASHA worker database seeded in Firestore
- [ ] PHC admin accounts created
- [ ] Blockchain Firestore rules set (immutable)
- [ ] FCM push notifications configured
- [ ] Play Store listing (India — Hindi + English)
- [ ] Offline SQLite cache for diagnosis history
- [ ] ABDM integration for ABHA ID linking
- [ ] PM e-Sanjeevani API integration for telemedicine

---

## 📋 Data Privacy Compliance

### DPDP Act 2023 (India's Data Protection Law)
- ✅ Explicit consent on registration
- ✅ Minimal data collection by role
- ✅ Patient controls their own records
- ✅ Data stored in India (Firebase India region: asia-south1)

### ABDM (Ayushman Bharat Digital Mission)
- Link ABHA ID on registration
- Sync health records to ABDM health locker
- Use FHIR R4 format for data exchange

---

*ArogyaAI v2.0 — Team Fantastic Four | GDG Code Vyuh | SDG 3: Good Health*
