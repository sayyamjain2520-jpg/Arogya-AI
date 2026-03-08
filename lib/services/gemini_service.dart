import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/models.dart';
import 'dataset_knowledge.dart';

class GeminiService {
  static const String _apiKey = 'AIzaSyAMywxV4wgnH_1K0HAamt8ZK7sMRf5fRgA';
  static const String _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent';

  static Future<String> _generate(String prompt, {String? systemInstruction}) async {
    try {
      final body = {
        'contents': [
          {'role': 'user', 'parts': [{'text': prompt}]}
        ],
        if (systemInstruction != null)
          'systemInstruction': {'parts': [{'text': systemInstruction}]},
        'generationConfig': {
          'temperature': 0.3,
          'maxOutputTokens': 1024,
        }
      };
      final response = await http.post(
        Uri.parse('$_baseUrl?key=$_apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['candidates']?[0]?['content']?['parts']?[0]?['text'] ?? '';
      }
      return '';
    } catch (e) {
      return '';
    }
  }

  static Future<DiagnosisResult> diagnoseSymptoms({
    required String symptoms,
    required int age,
    required String gender,
    required String duration,
  }) async {
    final system = DatasetKnowledge.systemContext + '''
Analyze symptoms and respond ONLY in this exact JSON format with no markdown:
{"condition":"Condition name","confidence":85,"severity":"Low|Medium|High|Critical",
"recommendation":"Brief recommendation in 1-2 sentences","medicines":["Med1 dose","Med2 dose"],
"followup":"Follow-up instruction","language_note":"Key advice in Hindi"}''';
    final likelyConditions = DatasetKnowledge.getConditionsForAge(age);
    final prompt = 'Patient: $age year old $gender\nSymptoms: $symptoms\nDuration: $duration\nLikely conditions for age: ${likelyConditions.join(", ")}\nAnalyze and diagnose.';
    final raw = await _generate(prompt, systemInstruction: system);
    try {
      final cleaned = raw.replaceAll(RegExp(r'```json|```'), '').trim();
      final json = jsonDecode(cleaned);
      return DiagnosisResult.fromJson(json);
    } catch (_) {
      return DiagnosisResult.fallback;
    }
  }

  static Future<Map<String, dynamic>> analyzeImage(String imageType) async {
    const system = '''You are ArogyaAI image diagnostic AI.
Respond ONLY in JSON: {"primary_condition":"Condition","confidence":82,
"secondary":["Alt 1","Alt 2"],"severity":"Low|Medium|High","findings":"Clinical findings",
"action":"Recommended action"}''';
    final raw = await _generate('Image type: $imageType. Simulate diagnosis for rural Indian healthcare.', systemInstruction: system);
    try {
      return jsonDecode(raw.replaceAll(RegExp(r'```json|```'), '').trim());
    } catch (_) {
      return {'primary_condition': 'Fungal Skin Infection', 'confidence': 84, 'secondary': ['Eczema'], 'severity': 'Low', 'findings': 'Circular lesion detected.', 'action': 'Apply antifungal cream twice daily'};
    }
  }

  static Future<Map<String, dynamic>> offlineTriage({
    required double temperature,
    required int systolicBP,
    required int heartRate,
    required int spo2,
    required String complaint,
  }) async {
    const system = '''You are emergency triage AI for rural India.
Respond ONLY in JSON: {"urgency":"Low|Medium|High|Critical","score":7,
"reason":"Brief reason","actions":["Action 1","Action 2","Action 3"],
"dispatch_ambulance":false,"time_to_care":"Within X hours"}''';
    final prompt = 'Vitals: Temp ${temperature.toStringAsFixed(1)}F, BP $systolicBP mmHg, HR $heartRate bpm, SpO2 $spo2%. Complaint: $complaint';
    final raw = await _generate(prompt, systemInstruction: system);
    try {
      return jsonDecode(raw.replaceAll(RegExp(r'```json|```'), '').trim());
    } catch (_) {
      return {'urgency': 'High', 'score': 7, 'reason': 'Abnormal vitals.', 'actions': ['Keep calm', 'Give oxygen', 'Call 108'], 'dispatch_ambulance': true, 'time_to_care': 'Within 30 minutes'};
    }
  }

  static Future<String> chat(String message, List<ChatMessage> history) async {
    final system = DatasetKnowledge.systemContext + '\nYou are ArogyaAI assistant. Help rural Indian patients. Reply in 2-3 sentences in simple Hindi or English.';
    final historyText = history.takeLast(4).map((m) => '${m.isUser ? "Patient" : "AI"}: ${m.text}').join('\n');
    final reply = await _generate('$historyText\nPatient: $message', systemInstruction: system);
    return reply.isNotEmpty ? reply : 'Please share your symptoms with the doctor for proper diagnosis.';
  }

  static Future<String> outbreakPrediction(String district) async {
    const system = 'You are ArogyaAI outbreak prediction AI for rural India. Provide 2-sentence risk update.';
    final raw = await _generate('Disease outbreak risk for $district this week.', systemInstruction: system);
    return raw.isNotEmpty ? raw : 'Dengue risk elevated. Continue vector control measures.';
  }

  static Future<String> translate(String text, String targetLanguage) async {
    final raw = await _generate('Translate to $targetLanguage. Return only translation: "$text"');
    return raw.isNotEmpty ? raw : text;
  }

  static Future<DiagnosisResult> getAdviceForDiagnosis({
    required String disease,
    required int confidence,
    required String symptoms,
    required int age,
    required String gender,
  }) async {
    final datasetMeds = DatasetKnowledge.getRecommendedMedications(disease);
    final urgency = DatasetKnowledge.getTypicalUrgency(disease);
    final system = DatasetKnowledge.systemContext + '\nGive treatment advice in JSON: {"recommendation":"advice","medicines":["Med1"],"followup":"instruction","severity":"Low|Medium|High|Critical","language_note":"Hindi advice"}';
    final prompt = 'Diagnosed: $disease ($confidence% confidence)\nPatient: ${age}y $gender. Symptoms: $symptoms\nDataset medications: ${datasetMeds.join(", ")}\nTypical urgency: $urgency';
    final raw = await _generate(prompt, systemInstruction: system);
    try {
      final json = jsonDecode(raw.replaceAll(RegExp(r'```json|```'), '').trim());
      return DiagnosisResult(
        condition: disease, confidence: confidence,
        severity: UrgencyLevelExt.fromString(json['severity'] ?? 'medium'),
        recommendation: json['recommendation'] ?? 'Consult a doctor.',
        medicines: List<String>.from(json['medicines'] ?? []),
        followUp: json['followup'] ?? 'Visit PHC if no improvement',
        languageNote: json['language_note'] ?? '',
        mode: DiagnosisMode.voice,
      );
    } catch (_) {
      return DiagnosisResult.fallback;
    }
  }
}

extension IterableExtension<T> on Iterable<T> {
  Iterable<T> takeLast(int n) {
    final list = toList();
    return list.sublist(list.length > n ? list.length - n : 0);
  }
}
