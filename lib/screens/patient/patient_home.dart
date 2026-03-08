import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../patient/diagnosis_screen.dart';
import '../shared/maps_screen.dart';
import '../patient/reminders_screen.dart';
import '../shared/telemedicine_screen.dart';
import '../patient/health_records_screen.dart';
import '../patient/sos_screen.dart';

// ═══════════════════════════════════════════════════════════════════
// PATIENT HOME — Simple, picture-based UI for rural patients
// Large buttons, Hindi labels, minimal text
// ═══════════════════════════════════════════════════════════════════

class PatientHome extends StatelessWidget {
  const PatientHome({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppState>().currentUser;
    final greeting = _getGreeting();

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Greeting banner
          _GreetingBanner(user: user, greeting: greeting),
          const SizedBox(height: 20),

          // Big action grid — PRIMARY actions
          _SectionLabel(hi: 'आज क्या करना है?', en: 'What do you need?'),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12,
            childAspectRatio: 0.92,
            children: [
              _BigActionCard(
                emoji: '🗣️',
                labelHi: 'बीमारी बताएं',
                labelEn: 'Tell Symptoms',
                color: AppColors.patientAccent,
                bgColor: AppColors.infoLt,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DiagnosisScreen())),
              ),
              _BigActionCard(
                emoji: '📸',
                labelHi: 'फोटो से पहचान',
                labelEn: 'Photo Diagnosis',
                color: const Color(0xFF7B1FA2),
                bgColor: const Color(0xFFF3E5F5),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DiagnosisScreen(initialMode: DiagnosisMode.image))),
              ),
              _BigActionCard(
                emoji: '🏥',
                labelHi: 'नजदीकी अस्पताल',
                labelEn: 'Find Hospital',
                color: AppColors.green,
                bgColor: AppColors.successLt,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MapsScreen())),
              ),
              _BigActionCard(
                emoji: '📹',
                labelHi: 'डॉक्टर से बात',
                labelEn: 'Video Doctor',
                color: const Color(0xFF00897B),
                bgColor: const Color(0xFFE0F2F1),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TelemedicineScreen())),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Quick access row
          _SectionLabel(hi: 'जल्दी पहुँच', en: 'Quick Access'),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _SmallCard(
              icon: Icons.medication_rounded, emoji: '💊',
              labelHi: 'दवाई याद', labelEn: 'Reminders',
              color: AppColors.warning,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RemindersScreen())),
            )),
            const SizedBox(width: 10),
            Expanded(child: _SmallCard(
              icon: Icons.folder_rounded, emoji: '📋',
              labelHi: 'स्वास्थ्य रिकॉर्ड', labelEn: 'Health Records',
              color: AppColors.info,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HealthRecordsScreen())),
            )),
            const SizedBox(width: 10),
            Expanded(child: _SmallCard(
              icon: Icons.emergency_rounded, emoji: '🚨',
              labelHi: 'आपातकाल', labelEn: 'Emergency',
              color: AppColors.danger,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SosScreen())),
            )),
          ]),

          const SizedBox(height: 20),

          // Blockchain-verified health card
          _HealthIdCard(user: user),

          const SizedBox(height: 20),

          // Tip of the day
          _HealthTip(),

          const SizedBox(height: 80),
        ],
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'सुप्रभात 🌅';
    if (hour < 17) return 'नमस्ते 🙏';
    return 'शुभ संध्या 🌙';
  }
}

// ═══════════════════════════════════════════════════════════════════
// GREETING BANNER
// ═══════════════════════════════════════════════════════════════════

class _GreetingBanner extends StatelessWidget {
  final AppUser? user;
  final String greeting;
  const _GreetingBanner({required this.user, required this.greeting});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppGradients.patient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(
          color: AppColors.patientAccent.withOpacity(0.2),
          blurRadius: 16, offset: const Offset(0, 4),
        )],
      ),
      child: Row(children: [
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(greeting, style: const TextStyle(
              color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600,
            )),
            const SizedBox(height: 4),
            Text('${user?.name ?? 'दोस्त'}!', style: const TextStyle(
              color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900,
            )),
            const SizedBox(height: 2),
            Text(user?.village ?? '', style: const TextStyle(
              color: Colors.white70, fontSize: 12,
            )),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('आपका स्वास्थ्य, हमारी जिम्मेदारी 💪',
                style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        )),
        Column(children: [
          Container(
            width: 60, height: 60,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(child: Text('🙏', style: TextStyle(fontSize: 30))),
          ),
          const SizedBox(height: 8),
          const Text('ABDM', style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w700)),
          const Text('🔒 Verified', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600)),
        ]),
      ]),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// BIG ACTION CARD — 2x2 grid, primary actions
// ═══════════════════════════════════════════════════════════════════

class _BigActionCard extends StatefulWidget {
  final String emoji, labelHi, labelEn;
  final Color color, bgColor;
  final VoidCallback onTap;

  const _BigActionCard({
    required this.emoji, required this.labelHi, required this.labelEn,
    required this.color, required this.bgColor, required this.onTap,
  });

  @override
  State<_BigActionCard> createState() => _BigActionCardState();
}

class _BigActionCardState extends State<_BigActionCard> with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 100));
    _scale = Tween<double>(begin: 1.0, end: 0.95).animate(_c);
  }

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) { HapticFeedback.mediumImpact(); _c.forward(); },
      onTapUp: (_) { _c.reverse(); widget.onTap(); },
      onTapCancel: () => _c.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          decoration: BoxDecoration(
            color: widget.bgColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: widget.color.withOpacity(0.2)),
            boxShadow: [BoxShadow(
              color: widget.color.withOpacity(0.1),
              blurRadius: 12, offset: const Offset(0, 3),
            )],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 64, height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(
                      color: widget.color.withOpacity(0.15),
                      blurRadius: 8, offset: const Offset(0, 2),
                    )],
                  ),
                  child: Center(child: Text(widget.emoji, style: const TextStyle(fontSize: 32))),
                ),
                const SizedBox(height: 12),
                Text(widget.labelHi, style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w800, color: widget.color,
                )),
                const SizedBox(height: 2),
                Text(widget.labelEn, style: const TextStyle(
                  fontSize: 11, color: AppColors.textLight, fontWeight: FontWeight.w500,
                )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// SMALL CARD — horizontal strip
// ═══════════════════════════════════════════════════════════════════

class _SmallCard extends StatelessWidget {
  final IconData icon;
  final String emoji, labelHi, labelEn;
  final Color color;
  final VoidCallback onTap;

  const _SmallCard({
    required this.icon, required this.emoji,
    required this.labelHi, required this.labelEn,
    required this.color, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () { HapticFeedback.lightImpact(); onTap(); },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.2)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)],
        ),
        child: Column(children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 6),
          Text(labelHi, style: TextStyle(
            fontSize: 12, fontWeight: FontWeight.w700, color: color,
          ), textAlign: TextAlign.center),
          Text(labelEn, style: const TextStyle(
            fontSize: 10, color: AppColors.textLight,
          ), textAlign: TextAlign.center),
        ]),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// BLOCKCHAIN HEALTH ID CARD
// ═══════════════════════════════════════════════════════════════════

class _HealthIdCard extends StatelessWidget {
  final AppUser? user;
  const _HealthIdCard({required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1B3A4B), Color(0xFF0D2234)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(children: [
        Row(children: [
          const Text('🏥', style: TextStyle(fontSize: 20)),
          const SizedBox(width: 8),
          const Text('ABHA Health Card', style: TextStyle(
            color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600,
          )),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Row(children: [
              Icon(Icons.lock_rounded, color: Colors.greenAccent, size: 12),
              SizedBox(width: 4),
              Text('Blockchain Verified', style: TextStyle(
                color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.w700,
              )),
            ]),
          ),
        ]),
        const SizedBox(height: 14),
        Row(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(user?.name ?? 'Patient', style: const TextStyle(
              color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800,
            )),
            const SizedBox(height: 4),
            Text(user?.abhaId ?? '— — — — — —', style: const TextStyle(
              color: Colors.white60, fontSize: 13, letterSpacing: 1.5,
              fontFamily: 'monospace',
            )),
          ]),
          const Spacer(),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            const Text('🇮🇳', style: TextStyle(fontSize: 22)),
            const Text('ABDM', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w700)),
          ]),
        ]),
        const SizedBox(height: 12),
        Divider(color: Colors.white.withOpacity(0.1)),
        const SizedBox(height: 8),
        Row(children: [
          _CardDetail('गाँव', user?.village ?? '—'),
          const SizedBox(width: 24),
          _CardDetail('जिला', user?.district ?? '—'),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              gradient: AppGradients.saffron,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text('QR देखें', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
          ),
        ]),
      ]),
    );
  }
}

class _CardDetail extends StatelessWidget {
  final String label, value;
  const _CardDetail(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.w600)),
      Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
    ]);
  }
}

// ═══════════════════════════════════════════════════════════════════
// HEALTH TIP
// ═══════════════════════════════════════════════════════════════════

class _HealthTip extends StatelessWidget {
  final _tips = const [
    ('💧', 'रोज 8 गिलास पानी पिएं', 'Drink 8 glasses of water daily'),
    ('🌿', 'हरी सब्जियाँ ज़रूर खाएं', 'Eat green vegetables daily'),
    ('😴', 'रात को 7-8 घंटे सोएं', 'Sleep 7-8 hours at night'),
    ('🚶', 'रोज 30 मिनट चलें', 'Walk 30 minutes daily'),
    ('🧼', 'खाने से पहले हाथ धोएं', 'Wash hands before eating'),
  ];

  @override
  Widget build(BuildContext context) {
    final tip = _tips[DateTime.now().day % _tips.length];
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.successLt,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.success.withOpacity(0.2)),
      ),
      child: Row(children: [
        Text(tip.$1, style: const TextStyle(fontSize: 28)),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('आज की स्वास्थ्य टिप  •  Health Tip', style: TextStyle(
              fontSize: 10, color: AppColors.success, fontWeight: FontWeight.w700,
            )),
            const SizedBox(height: 2),
            Text(tip.$2, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textDark)),
            Text(tip.$3, style: const TextStyle(fontSize: 12, color: AppColors.textMid)),
          ],
        )),
      ]),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// SECTION LABEL
// ═══════════════════════════════════════════════════════════════════

class _SectionLabel extends StatelessWidget {
  final String hi, en;
  const _SectionLabel({required this.hi, required this.en});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Text(hi, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark)),
      const SizedBox(width: 8),
      Text(en, style: const TextStyle(fontSize: 12, color: AppColors.textLight, fontWeight: FontWeight.w500)),
    ]);
  }
}
