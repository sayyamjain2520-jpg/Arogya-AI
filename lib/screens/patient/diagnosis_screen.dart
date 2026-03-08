import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../services/gemini_service.dart';
import '../../theme/app_theme.dart';

// ═══════════════════════════════════════════════════════════════════
// DIAGNOSIS SCREEN — Works for both Patient and ASHA roles
// Shows different fields and result detail based on who is using it
// Saves result to blockchain chain
// ═══════════════════════════════════════════════════════════════════

class DiagnosisScreen extends StatefulWidget {
  final DiagnosisMode initialMode;
  const DiagnosisScreen({super.key, this.initialMode = DiagnosisMode.voice});

  @override
  State<DiagnosisScreen> createState() => _DiagnosisScreenState();
}

class _DiagnosisScreenState extends State<DiagnosisScreen> with TickerProviderStateMixin {
  late DiagnosisMode _mode;
  bool _isRecording = false;
  bool _isAnalyzing = false;
  DiagnosisResult? _result;
  final _symptomsCtrl = TextEditingController();
  final _ageCtrl = TextEditingController(text: '35');
  String _selectedGender = 'Male';
  String _selectedDuration = '2-3 दिन';
  String _selectedLang = 'हिंदी';

  late AnimationController _micCtrl;
  late Animation<double> _micPulse;
  late AnimationController _resultCtrl;
  late Animation<double> _resultFade;

  final _languages = ['हिंदी', 'English', 'मराठी', 'தமிழ்', 'తెలుగు', 'বাংলা', 'ਪੰਜਾਬੀ'];
  final _durations = ['1 दिन', '2-3 दिन', '1 हफ्ता', '2 हफ्ते', '1 महीना', '1 महीने से ज्यादा'];

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    _micCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))
        ..repeat(reverse: true);
    _micPulse = Tween<double>(begin: 1.0, end: 1.15).animate(
        CurvedAnimation(parent: _micCtrl, curve: Curves.easeInOut));
    _resultCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _resultFade = CurvedAnimation(parent: _resultCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _micCtrl.dispose(); _resultCtrl.dispose();
    _symptomsCtrl.dispose(); _ageCtrl.dispose();
    super.dispose();
  }

  void _toggleRecording() {
    HapticFeedback.mediumImpact();
    setState(() => _isRecording = !_isRecording);
    if (_isRecording) {
      Future.delayed(const Duration(seconds: 3), () {
        if (_isRecording && mounted) {
          setState(() {
            _isRecording = false;
            _symptomsCtrl.text = 'बुखार है तीन दिन से, सिर में दर्द और खांसी भी है';
          });
        }
      });
    }
  }

  void _analyze() async {
    if (_symptomsCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('कृपया लक्षण बताएं / Please describe symptoms')),
      );
      return;
    }
    setState(() { _isAnalyzing = true; _result = null; });

    // FIXED: Now calls real Gemini API
    final result = await GeminiService.diagnoseSymptoms(
      symptoms: _symptomsCtrl.text,
      age: int.tryParse(_ageCtrl.text) ?? 35,
      gender: _selectedGender,
      duration: _selectedDuration,
    );
    if (mounted) {
      setState(() { _result = result; _isAnalyzing = false; });
      _resultCtrl.forward(from: 0);

      // Save to blockchain
      final appState = context.read<AppState>();
      appState.addRecord(
        patientId: appState.currentUser?.id ?? 'unknown',
        recordType: 'diagnosis',
        data: {
          'condition': result.condition,
          'confidence': result.confidence,
          'severity': result.severityLabel,
          'advice': result.recommendation,
          'medicines': result.medicines,
          'followUp': result.followUp,
          'vitals': null,
          'notes': 'Recorded via ${_mode.name} input',
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final role = context.watch<AppState>().role ?? UserRole.patient;
    final isAsha = role != UserRole.patient;
    final accent = AppTheme.accentForRole(role);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('AI निदान', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          Text('AI Diagnosis', style: TextStyle(fontSize: 11, color: AppColors.textLight)),
        ]),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: _ModeSelector(
            current: _mode, onChanged: (m) => setState(() => _mode = m), accent: accent,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),

          // Input section based on mode
          if (_mode == DiagnosisMode.voice) _VoiceInput(
            isRecording: _isRecording,
            micPulse: _micPulse,
            onToggle: _toggleRecording,
            symptomsCtrl: _symptomsCtrl,
            accent: accent,
          ),

          if (_mode == DiagnosisMode.image) _ImageInput(accent: accent),

          if (_mode == DiagnosisMode.text || _mode == DiagnosisMode.voice)
            _PatientDetails(
              ageCtrl: _ageCtrl,
              gender: _selectedGender,
              duration: _selectedDuration,
              language: _selectedLang,
              durations: _durations,
              languages: _languages,
              onGenderChanged: (g) => setState(() => _selectedGender = g),
              onDurationChanged: (d) => setState(() => _selectedDuration = d),
              onLangChanged: (l) => setState(() => _selectedLang = l),
              isAsha: isAsha,
            ),

          const SizedBox(height: 16),

          // Analyze button
          if (_mode != DiagnosisMode.image)
            SizedBox(
              width: double.infinity, height: 56,
              child: ElevatedButton(
                onPressed: _isAnalyzing ? null : _analyze,
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: _isAnalyzing
                    ? Row(mainAxisAlignment: MainAxisAlignment.center, children: const [
                        SizedBox(width: 20, height: 20, child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white)),
                        SizedBox(width: 12),
                        Text('Gemini AI सोच रहा है...', style: TextStyle(color: Colors.white, fontSize: 15)),
                      ])
                    : const Text('🧠 AI से निदान करें  •  Diagnose', style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white)),
              ),
            ),

          // Result
          if (_result != null) ...[
            const SizedBox(height: 20),
            FadeTransition(
              opacity: _resultFade,
              child: _DiagnosisResult(result: _result!, role: role),
            ),
          ],

          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// MODE SELECTOR
// ═══════════════════════════════════════════════════════════════════

class _ModeSelector extends StatelessWidget {
  final DiagnosisMode current;
  final ValueChanged<DiagnosisMode> onChanged;
  final Color accent;

  const _ModeSelector({required this.current, required this.onChanged, required this.accent});

  @override
  Widget build(BuildContext context) {
    final modes = [
      (DiagnosisMode.voice, '🗣️', 'आवाज़'),
      (DiagnosisMode.image, '📸', 'फोटो'),
      (DiagnosisMode.text, '⌨️', 'टाइप'),
    ];

    return Container(
      color: AppColors.bgCard,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(children: modes.map((m) {
        final selected = m.$1 == current;
        return Expanded(child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: GestureDetector(
            onTap: () { HapticFeedback.selectionClick(); onChanged(m.$1); },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: selected ? accent.withOpacity(0.1) : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: selected ? accent.withOpacity(0.4) : AppColors.border),
              ),
              child: Column(children: [
                Text(m.$2, style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 2),
                Text(m.$3, style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w700,
                  color: selected ? accent : AppColors.textLight,
                )),
              ]),
            ),
          ),
        ));
      }).toList()),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// VOICE INPUT
// ═══════════════════════════════════════════════════════════════════

class _VoiceInput extends StatelessWidget {
  final bool isRecording;
  final Animation<double> micPulse;
  final VoidCallback onToggle;
  final TextEditingController symptomsCtrl;
  final Color accent;

  const _VoiceInput({
    required this.isRecording, required this.micPulse,
    required this.onToggle, required this.symptomsCtrl, required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      // Mic button
      Center(child: GestureDetector(
        onTap: onToggle,
        child: AnimatedBuilder(
          animation: micPulse,
          builder: (_, child) => Transform.scale(
            scale: isRecording ? micPulse.value : 1.0,
            child: child,
          ),
          child: Container(
            width: 120, height: 120,
            decoration: BoxDecoration(
              color: isRecording ? AppColors.danger : accent,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(
                color: (isRecording ? AppColors.danger : accent).withOpacity(0.35),
                blurRadius: 24, spreadRadius: isRecording ? 8 : 0,
              )],
            ),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                color: Colors.white, size: 44),
              Text(isRecording ? 'बोल रहे हैं...' : 'बोलें', style: const TextStyle(
                color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700,
              )),
            ]),
          ),
        ),
      )),

      const SizedBox(height: 12),
      Text(
        isRecording ? '🔴 सुन रहा हूँ... (Recording...)' : 'माइक पर टैप करें और लक्षण बोलें',
        style: TextStyle(
          fontSize: 13, color: isRecording ? AppColors.danger : AppColors.textMid,
          fontWeight: FontWeight.w600,
        ),
        textAlign: TextAlign.center,
      ),

      const SizedBox(height: 16),

      // Transcript
      Container(
        decoration: BoxDecoration(
          color: AppColors.bgMuted,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: TextField(
          controller: symptomsCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'या यहाँ टाइप करें...  •  Or type symptoms here',
            border: InputBorder.none,
            contentPadding: EdgeInsets.all(14),
          ),
          style: const TextStyle(fontSize: 14, height: 1.5),
        ),
      ),
    ]);
  }
}

// ═══════════════════════════════════════════════════════════════════
// IMAGE INPUT
// ═══════════════════════════════════════════════════════════════════

class _ImageInput extends StatelessWidget {
  final Color accent;
  const _ImageInput({required this.accent});

  @override
  Widget build(BuildContext context) {
    final types = [
      ('🦠', 'त्वचा / चकत्ते', 'Skin / Rash'),
      ('👁️', 'आँख', 'Eye'),
      ('🩻', 'X-Ray', 'एक्स-रे'),
      ('🤕', 'चोट / घाव', 'Wound'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('किस चीज़ की फोटो है?\nWhat are you photographing?',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textDark, height: 1.5),
        ),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2, mainAxisSpacing: 10, crossAxisSpacing: 10,
          childAspectRatio: 1.4,
          children: types.map((t) => GestureDetector(
            onTap: () {
              showDialog(context: context, builder: (_) => AlertDialog(
                title: const Text('AI Analysis (Demo)'),
                content: const Text('Fungal Skin Infection detected (84% confidence)\n\n'
                    'Apply Clotrimazole cream 1% twice daily for 2 weeks.\nVisit PHC if no improvement.'),
                actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
              ));
            },
            child: Container(
              decoration: BoxDecoration(
                color: accent.withOpacity(0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: accent.withOpacity(0.2)),
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(t.$1, style: const TextStyle(fontSize: 28)),
                const SizedBox(height: 4),
                Text(t.$2, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: accent)),
                Text(t.$3, style: const TextStyle(fontSize: 10, color: AppColors.textLight)),
              ]),
            ),
          )).toList(),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity, height: 56,
          child: OutlinedButton.icon(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: accent, width: 1.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            icon: Icon(Icons.camera_alt_rounded, color: accent),
            label: Text('📷 फोटो खींचें / गैलरी से चुनें',
              style: TextStyle(color: accent, fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// PATIENT DETAILS FORM
// ═══════════════════════════════════════════════════════════════════

class _PatientDetails extends StatelessWidget {
  final TextEditingController ageCtrl;
  final String gender, duration, language;
  final List<String> durations, languages;
  final ValueChanged<String> onGenderChanged, onDurationChanged, onLangChanged;
  final bool isAsha;

  const _PatientDetails({
    required this.ageCtrl, required this.gender, required this.duration,
    required this.language, required this.durations, required this.languages,
    required this.onGenderChanged, required this.onDurationChanged,
    required this.onLangChanged, required this.isAsha,
  });

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 16),
      const _FieldLabel('मरीज की जानकारी', 'Patient Details'),
      const SizedBox(height: 10),

      // Age + Gender row
      Row(children: [
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('उम्र  •  Age', style: TextStyle(fontSize: 12, color: AppColors.textMid, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            TextField(
              controller: ageCtrl,
              keyboardType: TextInputType.number,
              maxLength: 3,
              decoration: const InputDecoration(counterText: '', hintText: 'वर्ष / Years'),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ],
        )),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('लिंग  •  Gender', style: TextStyle(fontSize: 12, color: AppColors.textMid, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Row(children: ['पुरुष', 'महिला'].map((g) {
              final selected = (g == 'पुरुष' && gender == 'Male') || (g == 'महिला' && gender == 'Female');
              return Expanded(child: Padding(
                padding: const EdgeInsets.only(right: 6),
                child: GestureDetector(
                  onTap: () => onGenderChanged(g == 'पुरुष' ? 'Male' : 'Female'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.green.withOpacity(0.1) : AppColors.bgMuted,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: selected ? AppColors.green : AppColors.border),
                    ),
                    child: Center(child: Text(g, style: TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700,
                      color: selected ? AppColors.green : AppColors.textMid,
                    ))),
                  ),
                ),
              ));
            }).toList()),
          ],
        )),
      ]),

      const SizedBox(height: 12),

      // Duration
      const Text('कितने समय से?  •  How long?', style: TextStyle(fontSize: 12, color: AppColors.textMid, fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: durations.map((d) {
          final selected = d == duration;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onDurationChanged(d),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? AppColors.saffron.withOpacity(0.1) : AppColors.bgCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: selected ? AppColors.saffron : AppColors.border),
                ),
                child: Text(d, style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600,
                  color: selected ? AppColors.saffron : AppColors.textMid,
                )),
              ),
            ),
          );
        }).toList()),
      ),

      // Language (shown for ASHA workers)
      if (isAsha) ...[
        const SizedBox(height: 12),
        const Text('भाषा  •  Language', style: TextStyle(fontSize: 12, color: AppColors.textMid, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: languages.map((l) {
            final selected = l == language;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => onLangChanged(l),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.ashaAccent.withOpacity(0.1) : AppColors.bgCard,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: selected ? AppColors.ashaAccent : AppColors.border),
                  ),
                  child: Text(l, style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600,
                    color: selected ? AppColors.ashaAccent : AppColors.textMid,
                  )),
                ),
              ),
            );
          }).toList()),
        ),
      ],
    ]);
  }
}

class _FieldLabel extends StatelessWidget {
  final String hi, en;
  const _FieldLabel(this.hi, this.en);
  @override
  Widget build(BuildContext context) => Row(children: [
    Text(hi, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textDark)),
    const SizedBox(width: 6),
    Text(en, style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
  ]);
}

// ═══════════════════════════════════════════════════════════════════
// DIAGNOSIS RESULT — Role-filtered display
// Patient sees simpler info; ASHA sees confidence scores + vitals
// ═══════════════════════════════════════════════════════════════════

class _DiagnosisResult extends StatelessWidget {
  final DiagnosisResult result;
  final UserRole role;
  const _DiagnosisResult({required this.result, required this.role});

  @override
  Widget build(BuildContext context) {
    final isAsha = role != UserRole.patient;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // Urgency banner
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: result.severityColor.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: result.severityColor.withOpacity(0.3)),
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: result.severityColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(_severityEmoji, style: const TextStyle(fontSize: 24)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(result.condition, style: const TextStyle(
                fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textDark,
              )),
              Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: result.severityColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(result.severityLabel, style: TextStyle(
                    fontSize: 11, color: result.severityColor, fontWeight: FontWeight.w800,
                  )),
                ),
                // ASHA sees confidence score, patients don't need the number
                if (isAsha) ...[
                  const SizedBox(width: 8),
                  Text('${result.confidence}% confidence', style: const TextStyle(
                    fontSize: 11, color: AppColors.textLight,
                  )),
                ],
              ]),
            ],
          )),
        ]),
      ),

      const SizedBox(height: 14),

      // Advice
      _ResultSection(
        emoji: '💡',
        titleHi: 'क्या करें',
        titleEn: 'What To Do',
        child: Text(result.recommendation, style: const TextStyle(
          fontSize: 14, color: AppColors.textDark, height: 1.6,
        )),
      ),

      const SizedBox(height: 10),

      // Medicines
      _ResultSection(
        emoji: '💊',
        titleHi: 'दवाइयाँ',
        titleEn: 'Medicines',
        child: Column(
          children: result.medicines.map((m) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(width: 6, height: 6, margin: const EdgeInsets.only(top: 5, right: 8),
                decoration: const BoxDecoration(color: AppColors.green, shape: BoxShape.circle)),
              Expanded(child: Text(m, style: const TextStyle(fontSize: 13, height: 1.4))),
            ]),
          )).toList(),
        ),
      ),

      const SizedBox(height: 10),

      // Follow-up
      _ResultSection(
        emoji: '📅',
        titleHi: 'फॉलो-अप',
        titleEn: 'Follow-Up',
        child: Text(result.followUp, style: const TextStyle(fontSize: 13, color: AppColors.textMid, height: 1.4)),
      ),

      // ASHA-only: Hindi note
      if (result.languageNote.isNotEmpty) ...[
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.infoLt,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.info.withOpacity(0.2)),
          ),
          child: Row(children: [
            const Text('🗣️', style: TextStyle(fontSize: 16)),
            const SizedBox(width: 8),
            Expanded(child: Text(result.languageNote, style: const TextStyle(
              fontSize: 13, color: AppColors.info, fontWeight: FontWeight.w600,
            ))),
          ]),
        ),
      ],

      const SizedBox(height: 12),

      // Blockchain saved indicator
      Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.successLt,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.success.withOpacity(0.2)),
        ),
        child: const Row(children: [
          Icon(Icons.link_rounded, color: AppColors.success, size: 16),
          SizedBox(width: 6),
          Text('🔗 Blockchain पर सुरक्षित सहेजा गया  •  Saved to tamper-proof chain',
            style: TextStyle(fontSize: 11, color: AppColors.success, fontWeight: FontWeight.w600)),
        ]),
      ),
    ]);
  }

  String get _severityEmoji {
    switch (result.severity) {
      case UrgencyLevel.low: return '✅';
      case UrgencyLevel.medium: return '⚠️';
      case UrgencyLevel.high: return '🔴';
      case UrgencyLevel.critical: return '🚨';
    }
  }
}

class _ResultSection extends StatelessWidget {
  final String emoji, titleHi, titleEn;
  final Widget child;
  const _ResultSection({required this.emoji, required this.titleHi, required this.titleEn, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 6),
          Text(titleHi, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          const SizedBox(width: 6),
          Text(titleEn, style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
        ]),
        const SizedBox(height: 8),
        child,
      ]),
    );
  }
}
