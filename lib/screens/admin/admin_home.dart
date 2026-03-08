import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';

// ═══════════════════════════════════════════════════════════════════
// ADMIN / PHC DOCTOR HOME — Full analytics, outbreak alerts, ASHA mgmt
// ═══════════════════════════════════════════════════════════════════

class AdminHome extends StatelessWidget {
  const AdminHome({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppState>().currentUser;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _AdminHeader(user: user),
          const SizedBox(height: 20),
          _StatsRow(),
          const SizedBox(height: 20),
          _OutbreakAlert(),
          const SizedBox(height: 20),
          _DiseaseBreakdown(),
          const SizedBox(height: 20),
          _AshaWorkerStatus(),
          const SizedBox(height: 20),
          _RecentActivity(),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

class _AdminHeader extends StatelessWidget {
  final AppUser? user;
  const _AdminHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppGradients.admin,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(children: [
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('PHC Dashboard', style: TextStyle(color: Colors.white70, fontSize: 13)),
            Text(user?.name ?? 'Admin', style: const TextStyle(
              color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900,
            )),
            Text('${user?.district ?? ''} District  •  Block Level',
              style: const TextStyle(color: Colors.white60, fontSize: 11),
            ),
            const SizedBox(height: 10),
            Row(children: [
              _AdminBadge('🏥 PHC ${user?.village ?? ''}'),
              const SizedBox(width: 6),
              _AdminBadge('📊 Full Access'),
            ]),
          ],
        )),
        Container(
          width: 56, height: 56,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(14),
          ),
          child: const Center(child: Text('🏥', style: TextStyle(fontSize: 28))),
        ),
      ]),
    );
  }
}

class _AdminBadge extends StatelessWidget {
  final String text;
  const _AdminBadge(this.text);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(6),
    ),
    child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600)),
  );
}

class _StatsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Row(children: const [
        Expanded(child: _StatCard('247', 'आज के निदान', '🩺', AppColors.green)),
        SizedBox(width: 10),
        Expanded(child: _StatCard('1,842', 'कुल मरीज', '👥', AppColors.patientAccent)),
      ]),
      const SizedBox(height: 10),
      Row(children: const [
        Expanded(child: _StatCard('12', 'हाई अर्जेंसी', '⚠️', AppColors.warning)),
        SizedBox(width: 10),
        Expanded(child: _StatCard('3', 'महामारी अलर्ट', '🦠', AppColors.danger)),
      ]),
    ]);
  }
}

class _StatCard extends StatelessWidget {
  final String value, label, emoji;
  final Color color;
  const _StatCard(this.value, this.label, this.emoji, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(children: [
        Text(emoji, style: const TextStyle(fontSize: 24)),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: color)),
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textMid)),
        ]),
      ]),
    );
  }
}

class _OutbreakAlert extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.dangerLt,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.danger.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [
            Text('🦠', style: TextStyle(fontSize: 20)),
            SizedBox(width: 8),
            Text('Outbreak Alert — Dengue', style: TextStyle(
              fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.danger,
            )),
          ]),
          const SizedBox(height: 8),
          const Text('Rajgurunagar area: 12 cases in last 7 days. AI predicts cluster spread risk HIGH.',
            style: TextStyle(fontSize: 13, color: AppColors.textDark, height: 1.4),
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: _AlertAction('📢 Alert ASHA', AppColors.danger, () {})),
            const SizedBox(width: 8),
            Expanded(child: _AlertAction('📊 View Map', AppColors.warning, () {})),
          ]),
        ],
      ),
    );
  }
}

class _AlertAction extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _AlertAction(this.label, this.color, this.onTap);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Center(child: Text(label, style: TextStyle(
          color: color, fontSize: 13, fontWeight: FontWeight.w700,
        ))),
      ),
    );
  }
}

class _DiseaseBreakdown extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final diseases = [
      ('Viral Fever', 87, AppColors.warning),
      ('Hypertension', 54, AppColors.danger),
      ('Malaria', 23, AppColors.patientAccent),
      ('Skin Infection', 18, AppColors.ashaAccent),
      ('Dengue', 12, AppColors.saffron),
    ];
    final total = diseases.map((d) => d.$2).reduce((a, b) => a + b);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: boxDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader('Top Diseases This Week 📈'),
          const SizedBox(height: 14),
          ...diseases.map((d) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(d.$1, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
                Text('${d.$2} cases', style: TextStyle(fontSize: 12, color: d.$3, fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: d.$2 / total,
                  backgroundColor: d.$3.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation(d.$3),
                  minHeight: 8,
                ),
              ),
            ]),
          )),
        ],
      ),
    );
  }
}

class _AshaWorkerStatus extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final workers = [
      ('Sunita Devi', 'Rajgurunagar', '14 patients today', true),
      ('Meena Patil', 'Takali', '9 patients today', true),
      ('Rekha Shinde', 'Nangaon', '2 patients today', false),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: boxDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader('ASHA Workers Status 👩‍⚕️'),
          const SizedBox(height: 12),
          ...workers.map((w) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: AppColors.ashaAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(child: Text('👩‍⚕️', style: TextStyle(fontSize: 18))),
              ),
              const SizedBox(width: 10),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(w.$1, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  Text('${w.$2}  •  ${w.$3}', style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
                ],
              )),
              Container(
                width: 10, height: 10,
                decoration: BoxDecoration(
                  color: w.$4 ? AppColors.success : AppColors.textLight,
                  shape: BoxShape.circle,
                ),
              ),
            ]),
          )),
        ],
      ),
    );
  }
}

class _RecentActivity extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final activities = [
      ('🩺', 'New diagnosis: Viral Fever', 'Sunita Devi • 5 min ago', AppColors.warning),
      ('🔗', 'Blockchain record added', 'Patient P042 • 12 min ago', AppColors.success),
      ('🚨', 'SOS resolved', 'Ramesh Kumar • 1 hr ago', AppColors.danger),
      ('📊', 'Village report submitted', 'Meena Patil • 2 hr ago', AppColors.info),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: boxDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader('Recent Activity ⚡'),
          const SizedBox(height: 12),
          ...activities.map((a) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: a.$4.withOpacity(0.1), borderRadius: BorderRadius.circular(10),
                ),
                child: Center(child: Text(a.$1, style: const TextStyle(fontSize: 18))),
              ),
              const SizedBox(width: 10),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a.$2, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  Text(a.$3, style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
                ],
              )),
            ]),
          )),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);
  @override
  Widget build(BuildContext context) => Text(text, style: const TextStyle(
    fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textDark,
  ));
}

final boxDecoration = BoxDecoration(
  color: AppColors.bgCard,
  borderRadius: BorderRadius.circular(16),
  border: Border.all(color: AppColors.border),
);
