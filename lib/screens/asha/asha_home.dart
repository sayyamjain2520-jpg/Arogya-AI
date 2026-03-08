import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../patient/diagnosis_screen.dart';
import '../asha/patient_list_screen.dart';
import '../asha/village_report_screen.dart';
import '../shared/telemedicine_screen.dart';
import '../shared/maps_screen.dart';

// ═══════════════════════════════════════════════════════════════════
// ASHA WORKER HOME — Focused on daily workflow
// Patient management, AI-assisted diagnosis, village health
// ═══════════════════════════════════════════════════════════════════

class AshaHome extends StatelessWidget {
  const AshaHome({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppState>().currentUser;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ASHA header
          _AshaHeader(user: user),
          const SizedBox(height: 20),

          // Today's stats
          _TodayStats(),
          const SizedBox(height: 20),

          // Quick actions
          const _SectionLabel(hi: 'आज का काम', en: "Today's Tasks"),
          const SizedBox(height: 12),
          _WorkflowGrid(),
          const SizedBox(height: 20),

          // Alert: patients needing follow-up
          _FollowUpAlert(),
          const SizedBox(height: 20),

          // Blockchain health: chain integrity
          _BlockchainStatus(),

          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

class _AshaHeader extends StatelessWidget {
  final AppUser? user;
  const _AshaHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppGradients.asha,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(
          color: AppColors.ashaAccent.withOpacity(0.25),
          blurRadius: 16, offset: const Offset(0, 4),
        )],
      ),
      child: Row(children: [
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('नमस्ते, 👩‍⚕️', style: TextStyle(color: Colors.white70, fontSize: 13)),
            Text(user?.name ?? 'ASHA Worker', style: const TextStyle(
              color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900,
            )),
            const SizedBox(height: 4),
            Text('ID: ${user?.employeeId ?? '—'}  •  ${user?.village ?? ''}',
              style: const TextStyle(color: Colors.white60, fontSize: 11),
            ),
            const SizedBox(height: 10),
            Row(children: const [
              _Badge('🏥 Rajgurunagar PHC'),
              SizedBox(width: 8),
              _Badge('⭐ Active'),
            ]),
          ],
        )),
        Column(children: [
          Container(
            width: 56, height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Center(child: Text('👩‍⚕️', style: TextStyle(fontSize: 28))),
          ),
          const SizedBox(height: 6),
          const Text('ASHA\nWorker', textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w600),
          ),
        ]),
      ]),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  const _Badge(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600)),
    );
  }
}

class _TodayStats extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(children: const [
      Expanded(child: _StatChip('14', 'मरीज आज', '👥', AppColors.ashaAccent)),
      SizedBox(width: 10),
      Expanded(child: _StatChip('3', 'फॉलो-अप', '📋', AppColors.warning)),
      SizedBox(width: 10),
      Expanded(child: _StatChip('1', 'हाई अलर्ट', '⚠️', AppColors.danger)),
    ]);
  }
}

class _StatChip extends StatelessWidget {
  final String value, label, emoji;
  final Color color;
  const _StatChip(this.value, this.label, this.emoji, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: color)),
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textMid), textAlign: TextAlign.center),
      ]),
    );
  }
}

class _WorkflowGrid extends StatelessWidget {
  const _WorkflowGrid();

  @override
  Widget build(BuildContext context) {
    final actions = [
      _WorkAction('🗣️', 'AI निदान करें', 'Voice/Photo Diagnosis', AppColors.patientAccent,
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DiagnosisScreen()))),
      _WorkAction('👥', 'मरीज देखें', 'View Patient List', AppColors.ashaAccent,
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PatientListScreen()))),
      _WorkAction('📊', 'गाँव रिपोर्ट', 'Village Report', AppColors.green,
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VillageReportScreen()))),
      _WorkAction('📹', 'डॉक्टर से पूछें', 'Consult Doctor', const Color(0xFF00897B),
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TelemedicineScreen()))),
      _WorkAction('🗺️', 'PHC नक्शा', 'Find PHC/Hospital', AppColors.saffron,
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MapsScreen()))),
      _WorkAction('💉', 'टीकाकरण', 'Vaccination Records', const Color(0xFFE64A19), () {}),
    ];

    return GridView.count(
      shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3, mainAxisSpacing: 10, crossAxisSpacing: 10,
      childAspectRatio: 0.85,
      children: actions.map((a) => _WorkActionCard(action: a)).toList(),
    );
  }
}

class _WorkAction {
  final String emoji, labelHi, labelEn;
  final Color color;
  final VoidCallback onTap;
  const _WorkAction(this.emoji, this.labelHi, this.labelEn, this.color, this.onTap);
}

class _WorkActionCard extends StatelessWidget {
  final _WorkAction action;
  const _WorkActionCard({required this.action});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () { HapticFeedback.lightImpact(); action.onTap(); },
      child: Container(
        decoration: BoxDecoration(
          color: action.color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: action.color.withOpacity(0.2)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(action.emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 6),
            Text(action.labelHi, style: TextStyle(
              fontSize: 12, fontWeight: FontWeight.w700, color: action.color,
            ), textAlign: TextAlign.center),
            Text(action.labelEn, style: const TextStyle(
              fontSize: 9, color: AppColors.textLight,
            ), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _FollowUpAlert extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final patients = [
      ('Ramesh Kumar', '45M', 'Fever', '2 दिन पुराना', AppColors.warning),
      ('Sunita Bai', '32F', 'High BP', 'URGENT', AppColors.danger),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [
            Text('⚠️', style: TextStyle(fontSize: 18)),
            SizedBox(width: 8),
            Text('फॉलो-अप की जरूरत  •  Needs Follow-up', style: TextStyle(
              fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textDark,
            )),
          ]),
          const SizedBox(height: 12),
          ...patients.map((p) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: p.$5.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(child: Text(p.$2[1] == 'M' ? '👨' : '👩',
                  style: const TextStyle(fontSize: 18))),
              ),
              const SizedBox(width: 10),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.$1, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  Text('${p.$2}  •  ${p.$3}', style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
                ],
              )),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: p.$5.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: p.$5.withOpacity(0.3)),
                ),
                child: Text(p.$4, style: TextStyle(
                  fontSize: 11, color: p.$5, fontWeight: FontWeight.w700,
                )),
              ),
            ]),
          )),
        ],
      ),
    );
  }
}

class _BlockchainStatus extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.successLt,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.success.withOpacity(0.2)),
      ),
      child: Row(children: [
        const Text('🔗', style: TextStyle(fontSize: 20)),
        const SizedBox(width: 10),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('Blockchain Chain: VERIFIED ✅', style: TextStyle(
              fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.success,
            )),
            Text('सभी मरीज रिकॉर्ड सुरक्षित हैं  •  All records tamper-proof',
              style: TextStyle(fontSize: 11, color: AppColors.textMid),
            ),
          ],
        )),
      ]),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String hi, en;
  const _SectionLabel({required this.hi, required this.en});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Text(hi, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark)),
      const SizedBox(width: 8),
      Text(en, style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
    ]);
  }
}
