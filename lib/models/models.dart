import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';

enum UserRole { patient, asha, admin }

class BlockchainRecord {
  final String id, patientId, previousHash, data, recordType, createdBy;
  final DateTime timestamp;
  final UserRole createdByRole;
  late final String hash;

  BlockchainRecord({
    required this.id, required this.patientId, required this.previousHash,
    required this.data, required this.recordType, required this.timestamp,
    required this.createdBy, required this.createdByRole,
  }) { hash = _computeHash(); }

  factory BlockchainRecord.fromJson(Map<String, dynamic> j) => BlockchainRecord(
    id: j['id'], patientId: j['patientId'], previousHash: j['previousHash'],
    data: j['data'], recordType: j['recordType'],
    timestamp: DateTime.parse(j['timestamp']),
    createdBy: j['createdBy'],
    createdByRole: UserRole.values.firstWhere((r) => r.name == j['createdByRole'], orElse: () => UserRole.asha),
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'patientId': patientId, 'previousHash': previousHash,
    'data': data, 'recordType': recordType, 'timestamp': timestamp.toIso8601String(),
    'createdBy': createdBy, 'createdByRole': createdByRole.name, 'hash': hash,
  };

  String _computeHash() {
    final c = '$id$patientId$previousHash$data$recordType${timestamp.millisecondsSinceEpoch}$createdBy';
    return sha256.convert(utf8.encode(c)).toString().substring(0, 16);
  }

  bool get isValid => hash == _computeHash();

  Map<String, dynamic> filterForRole(UserRole r) {
    Map<String, dynamic> d;
    try { d = jsonDecode(data) as Map<String, dynamic>; } catch (_) { return {}; }
    switch (r) {
      case UserRole.patient:
        return {'condition': d['condition'], 'advice': d['advice'], 'medicines': d['medicines'], 'followUp': d['followUp'], 'timestamp': timestamp.toIso8601String()};
      case UserRole.asha:
        return {'condition': d['condition'], 'confidence': d['confidence'], 'severity': d['severity'], 'advice': d['advice'], 'medicines': d['medicines'], 'vitals': d['vitals'], 'followUp': d['followUp'], 'notes': d['notes'], 'timestamp': timestamp.toIso8601String()};
      case UserRole.admin:
        return Map<String, dynamic>.from(d);
    }
  }
}

class AppUser {
  final String id, name, phone, village, district;
  final UserRole role;
  final String? abhaId, employeeId;
  final AppLanguage language;
  const AppUser({required this.id, required this.name, required this.phone, required this.role, required this.village, required this.district, this.abhaId, this.employeeId, this.language = AppLanguage.hindi});

  String get roleLabel => role == UserRole.patient ? 'Patient' : role == UserRole.asha ? 'ASHA Worker' : 'PHC Admin';
  String get roleEmoji => role == UserRole.patient ? '🙏' : role == UserRole.asha ? '👩‍⚕️' : '🏥';

  static AppUser get samplePatient => const AppUser(id: 'P001', name: 'Ramesh Kumar', phone: '9876543210', role: UserRole.patient, village: 'Rajgurunagar', district: 'Pune', abhaId: '34-1234-5678-9012', language: AppLanguage.hindi);
  static AppUser get sampleAsha => const AppUser(id: 'A001', name: 'Sunita Devi', phone: '9123456789', role: UserRole.asha, village: 'Rajgurunagar', district: 'Pune', employeeId: 'ASHA-PUN-0042', language: AppLanguage.marathi);
  static AppUser get sampleAdmin => const AppUser(id: 'D001', name: 'Dr. Priya Sharma', phone: '9000000001', role: UserRole.admin, village: 'Shirpur', district: 'Dhule', employeeId: 'PHC-DHL-007', language: AppLanguage.english);
}

class Patient {
  final String id, name, gender, abhaId, bloodGroup, phone, village, district;
  final int age;
  final List<String> allergies, chronicConditions;
  final String? lastDiagnosis;
  final UrgencyLevel? lastUrgency;

  const Patient({required this.id, required this.name, required this.age, required this.gender, this.abhaId = '', this.bloodGroup = 'B+', this.allergies = const [], this.chronicConditions = const [], this.phone = '', required this.village, required this.district, this.lastDiagnosis, this.lastUrgency});

  static const Patient sample = Patient(id: 'P001', name: 'Ramesh Kumar', age: 45, gender: 'Male', abhaId: '34-1234-5678-9012', bloodGroup: 'B+', allergies: ['Penicillin'], chronicConditions: ['Hypertension'], phone: '+91 98765 43210', village: 'Rajgurunagar', district: 'Pune', lastDiagnosis: 'Viral Fever', lastUrgency: UrgencyLevel.medium);

  static List<Patient> get sampleList => [
    sample,
    const Patient(id: 'P002', name: 'Sunita Bai', age: 32, gender: 'Female', bloodGroup: 'O+', phone: '+91 87654 32109', village: 'Rajgurunagar', district: 'Pune', chronicConditions: ['Hypertension'], lastDiagnosis: 'High BP', lastUrgency: UrgencyLevel.high),
    const Patient(id: 'P003', name: 'Manoj Patil', age: 58, gender: 'Male', bloodGroup: 'A+', phone: '+91 76543 21098', village: 'Nangaon', district: 'Pune', chronicConditions: ['Diabetes', 'Hypertension'], lastDiagnosis: 'Diabetes follow-up', lastUrgency: UrgencyLevel.medium),
    const Patient(id: 'P004', name: 'Priya Singh', age: 24, gender: 'Female', village: 'Takali', district: 'Pune', bloodGroup: 'B-', lastDiagnosis: 'Anemia', lastUrgency: UrgencyLevel.low),
    const Patient(id: 'P005', name: 'Raju Shinde', age: 8, gender: 'Male', village: 'Rajgurunagar', district: 'Pune', bloodGroup: 'AB+', lastDiagnosis: 'Viral Fever', lastUrgency: UrgencyLevel.low),
    const Patient(id: 'P006', name: 'Meena Desai', age: 44, gender: 'Female', village: 'Shirpur', district: 'Dhule', bloodGroup: 'O+', chronicConditions: ['Anemia'], lastDiagnosis: 'Chest pain', lastUrgency: UrgencyLevel.critical),
  ];
}

enum UrgencyLevel { low, medium, high, critical }

extension UrgencyLevelExt on UrgencyLevel {
  static UrgencyLevel fromString(String s) {
    switch (s.toLowerCase()) {
      case 'low': return UrgencyLevel.low;
      case 'medium': return UrgencyLevel.medium;
      case 'high': return UrgencyLevel.high;
      case 'critical': return UrgencyLevel.critical;
      default: return UrgencyLevel.medium;
    }
  }
  String get label { switch (this) { case UrgencyLevel.low: return 'Low Risk'; case UrgencyLevel.medium: return 'Moderate'; case UrgencyLevel.high: return 'High Risk'; case UrgencyLevel.critical: return 'CRITICAL'; } }
  Color get color { switch (this) { case UrgencyLevel.low: return const Color(0xFF22c55e); case UrgencyLevel.medium: return const Color(0xFFf59e0b); case UrgencyLevel.high: return const Color(0xFFf97316); case UrgencyLevel.critical: return const Color(0xFFef4444); } }
  String get emoji { switch (this) { case UrgencyLevel.low: return '✅'; case UrgencyLevel.medium: return '⚠️'; case UrgencyLevel.high: return '🔴'; case UrgencyLevel.critical: return '🚨'; } }
}

enum DiagnosisMode { voice, image, text, vitals }

class DiagnosisResult {
  final String condition, recommendation, followUp, languageNote;
  final int confidence;
  final UrgencyLevel severity;
  final List<String> medicines;
  final DiagnosisMode mode;
  final DateTime timestamp;

  DiagnosisResult({required this.condition, required this.confidence, required this.severity, required this.recommendation, required this.medicines, required this.followUp, this.languageNote = '', required this.mode, DateTime? timestamp}) : timestamp = timestamp ?? DateTime.now();

  // FIX: fromJson added
  factory DiagnosisResult.fromJson(Map<String, dynamic> j, {DiagnosisMode mode = DiagnosisMode.voice}) => DiagnosisResult(
    condition: j['condition'] as String? ?? 'Unknown',
    confidence: (j['confidence'] as num?)?.toInt() ?? 70,
    severity: UrgencyLevelExt.fromString(j['severity'] as String? ?? 'medium'),
    recommendation: j['recommendation'] as String? ?? 'Consult a doctor.',
    medicines: List<String>.from(j['medicines'] as List? ?? []),
    followUp: j['followup'] as String? ?? 'Visit PHC if symptoms persist',
    languageNote: j['language_note'] as String? ?? '',
    mode: mode,
  );

  // FIX: fallback getter added
  static DiagnosisResult get fallback => DiagnosisResult(
    condition: 'General Health Concern',
    confidence: 60,
    severity: UrgencyLevel.medium,
    recommendation: 'Your symptoms need proper evaluation. Please visit your nearest PHC or consult an ASHA worker.',
    medicines: ['Paracetamol 500mg if fever (every 6 hours)', 'ORS sachets if dehydrated'],
    followUp: 'Visit PHC within 24-48 hours',
    languageNote: 'कृपया नजदीकी PHC जाएं',
    mode: DiagnosisMode.voice,
  );

  Color get severityColor => severity.color;
  String get severityLabel => severity.label;
  String get severityEmoji => severity.emoji;

  static DiagnosisResult get sampleFever => DiagnosisResult(condition: 'Viral Fever with Upper Respiratory Infection', confidence: 87, severity: UrgencyLevel.medium, recommendation: 'Rest for 3-4 days. Take paracetamol for fever. Drink plenty of fluids. Visit PHC if fever exceeds 103°F or persists beyond 5 days.', medicines: ['Paracetamol 500mg (every 6 hours)', 'ORS sachets (x3 daily)', 'Vitamin C 500mg (once daily)'], followUp: 'Visit PHC in 3 days if no improvement. Return immediately if fever >103°F.', languageNote: 'बुखार के लिए पेरासिटामोल लें, तरल पदार्थ पिएं।', mode: DiagnosisMode.voice);

  Map<String, dynamic> toJson() => {'condition': condition, 'confidence': confidence, 'severity': severity.name, 'advice': recommendation, 'medicines': medicines, 'followUp': followUp, 'language_note': languageNote, 'mode': mode.name, 'timestamp': timestamp.toIso8601String()};
}

// FIX: ChatMessage was completely missing
class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  ChatMessage({required this.text, required this.isUser, DateTime? t}) : timestamp = t ?? DateTime.now();
}

class VitalSigns {
  final double? temperature;
  final int? heartRate, oxygenSat, bloodSugar;
  final String? bloodPressure;
  final double? weight;
  const VitalSigns({this.temperature, this.heartRate, this.bloodPressure, this.oxygenSat, this.weight, this.bloodSugar});
  static const VitalSigns sample = VitalSigns(temperature: 101.2, heartRate: 88, bloodPressure: '130/85', oxygenSat: 97, weight: 67.5, bloodSugar: 142);
  Map<String, dynamic> toJson() => {'temperature': temperature, 'heartRate': heartRate, 'bloodPressure': bloodPressure, 'oxygenSat': oxygenSat, 'weight': weight, 'bloodSugar': bloodSugar};
}

class MedicineReminder {
  final String id, medicineName, dose;
  final List<TimeOfDay> times;
  final int durationDays;
  final DateTime startDate;
  bool isActive;

  MedicineReminder({required this.id, required this.medicineName, required this.dose, required this.times, required this.durationDays, required this.startDate, this.isActive = true});

  bool get isComplete => DateTime.now().isAfter(startDate.add(Duration(days: durationDays)));
  int get daysRemaining => startDate.add(Duration(days: durationDays)).difference(DateTime.now()).inDays.clamp(0, durationDays);
  double get progress => (durationDays - daysRemaining) / durationDays;

  static List<MedicineReminder> get sampleList => [
    MedicineReminder(id: 'R001', medicineName: 'Paracetamol', dose: '500mg', times: const [TimeOfDay(hour: 8, minute: 0), TimeOfDay(hour: 14, minute: 0), TimeOfDay(hour: 20, minute: 0)], durationDays: 5, startDate: DateTime.now().subtract(const Duration(days: 1))),
    MedicineReminder(id: 'R002', medicineName: 'Amlodipine', dose: '5mg', times: const [TimeOfDay(hour: 8, minute: 0)], durationDays: 30, startDate: DateTime.now().subtract(const Duration(days: 10))),
    MedicineReminder(id: 'R003', medicineName: 'ORS Sachets', dose: '1 sachet in 1L water', times: const [TimeOfDay(hour: 7, minute: 0), TimeOfDay(hour: 13, minute: 0), TimeOfDay(hour: 19, minute: 0)], durationDays: 3, startDate: DateTime.now()),
  ];
}

enum AppLanguage { english, hindi, marathi, tamil, telugu, bengali, gujarati, kannada, malayalam, punjabi, odia, assamese, urdu }

extension AppLanguageExt on AppLanguage {
  String get label { const m = {AppLanguage.english: 'English', AppLanguage.hindi: 'हिंदी', AppLanguage.marathi: 'मराठी', AppLanguage.tamil: 'தமிழ்', AppLanguage.telugu: 'తెలుగు', AppLanguage.bengali: 'বাংলা', AppLanguage.gujarati: 'ગુજરાતી', AppLanguage.kannada: 'ಕನ್ನಡ', AppLanguage.malayalam: 'മലയാളം', AppLanguage.punjabi: 'ਪੰਜਾਬੀ', AppLanguage.odia: 'ଓଡ଼ିଆ', AppLanguage.assamese: 'অসমীয়া', AppLanguage.urdu: 'اردو'}; return m[this] ?? 'English'; }
  String get code { const m = {AppLanguage.english: 'en', AppLanguage.hindi: 'hi', AppLanguage.marathi: 'mr', AppLanguage.tamil: 'ta', AppLanguage.telugu: 'te', AppLanguage.bengali: 'bn', AppLanguage.gujarati: 'gu', AppLanguage.kannada: 'kn', AppLanguage.malayalam: 'ml', AppLanguage.punjabi: 'pa', AppLanguage.odia: 'or', AppLanguage.assamese: 'as', AppLanguage.urdu: 'ur'}; return m[this] ?? 'en'; }
}

class AppState extends ChangeNotifier {
  AppUser? _currentUser;
  AppLanguage _language = AppLanguage.hindi;
  bool _isOffline = false;
  final List<BlockchainRecord> _chain = [];
  final List<MedicineReminder> _reminders = [];
  final List<DiagnosisResult> _diagnosisHistory = [];

  AppUser? get currentUser => _currentUser;
  UserRole? get role => _currentUser?.role;
  AppLanguage get language => _language;
  bool get isOffline => _isOffline;
  List<BlockchainRecord> get chain => List.unmodifiable(_chain);
  List<MedicineReminder> get reminders => List.unmodifiable(_reminders);
  List<DiagnosisResult> get diagnosisHistory => List.unmodifiable(_diagnosisHistory);

  void login(AppUser user) { _currentUser = user; _language = user.language; if (_reminders.isEmpty) _reminders.addAll(MedicineReminder.sampleList); notifyListeners(); }
  void logout() { _currentUser = null; _chain.clear(); _reminders.clear(); _diagnosisHistory.clear(); notifyListeners(); }
  void setLanguage(AppLanguage l) { _language = l; notifyListeners(); }
  void setOffline(bool v) { _isOffline = v; notifyListeners(); }
  void addDiagnosisResult(DiagnosisResult r) { _diagnosisHistory.insert(0, r); notifyListeners(); }
  void addReminder(MedicineReminder r) { _reminders.add(r); notifyListeners(); }
  void toggleReminder(String id) { final i = _reminders.indexWhere((r) => r.id == id); if (i != -1) { _reminders[i].isActive = !_reminders[i].isActive; notifyListeners(); } }

  void addRecord({required String patientId, required String recordType, required Map<String, dynamic> data}) {
    final prev = _chain.isEmpty ? '0' * 16 : _chain.last.hash;
    _chain.add(BlockchainRecord(id: 'REC-${DateTime.now().millisecondsSinceEpoch}', patientId: patientId, previousHash: prev, data: jsonEncode(data), recordType: recordType, timestamp: DateTime.now(), createdBy: _currentUser?.id ?? 'system', createdByRole: _currentUser?.role ?? UserRole.asha));
    notifyListeners();
  }

  bool verifyChain() { for (int i = 1; i < _chain.length; i++) { if (_chain[i].previousHash != _chain[i-1].hash || !_chain[i].isValid) return false; } return true; }
}
