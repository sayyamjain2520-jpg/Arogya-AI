import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.bg,
    appBar: AppBar(title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
      Text('आँकड़े', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
      Text('District Analytics', style: TextStyle(fontSize: 11, color: AppColors.textLight)),
    ]), actions: [
      TextButton.icon(icon: const Icon(Icons.download_rounded, color: AppColors.green, size: 18), label: const Text('Export', style: TextStyle(color: AppColors.green, fontWeight: FontWeight.w700, fontSize: 12)), onPressed: () {}),
    ]),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      _DistrictOverview(),
      const SizedBox(height: 16),
      _MonthlyTrend(),
      const SizedBox(height: 16),
      _TopConditions(),
      const SizedBox(height: 16),
      _AshaPerformance(),
      const SizedBox(height: 16),
      _VertexAIInsights(),
      const SizedBox(height: 80),
    ]),
  );
}

class _DistrictOverview extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(gradient: AppGradients.admin, borderRadius: BorderRadius.circular(16)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Dhule District  •  This Month', style: TextStyle(color: Colors.white70, fontSize: 12)),
      const SizedBox(height: 10),
      Row(children: const [
        Expanded(child: _BigStat('1,842', 'Total Patients')),
        Expanded(child: _BigStat('247', 'Today')),
        Expanded(child: _BigStat('94%', 'Coverage')),
        Expanded(child: _BigStat('3', 'Alerts')),
      ]),
    ]),
  );
}

class _BigStat extends StatelessWidget {
  final String v, l;
  const _BigStat(this.v, this.l);
  @override
  Widget build(BuildContext context) => Column(children: [
    Text(v, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
    Text(l, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white60, fontSize: 9)),
  ]);
}

class _MonthlyTrend extends StatelessWidget {
  final _weeks = const [42, 58, 71, 95, 87, 103, 119, 134, 117, 142, 156, 168];
  final _labels = const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  @override
  Widget build(BuildContext context) {
    final max = _weeks.reduce((a, b) => a > b ? a : b).toDouble();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Monthly Diagnoses Trend 📈', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        SizedBox(height: 80, child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: List.generate(_weeks.length, (i) => Expanded(child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
            Container(height: (_weeks[i] / max * 70), decoration: BoxDecoration(color: i == _weeks.length - 1 ? AppColors.adminAccent : AppColors.adminAccent.withOpacity(0.4), borderRadius: BorderRadius.circular(3))),
            const SizedBox(height: 4),
            Text(_labels[i], style: const TextStyle(fontSize: 7, color: AppColors.textLight)),
          ]),
        ))))),
        const SizedBox(height: 6),
        Row(children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(color: AppColors.adminAccent, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 4),
          const Text('↑ 40% vs last year — strong growth', style: TextStyle(fontSize: 11, color: AppColors.success, fontWeight: FontWeight.w600)),
        ]),
      ]),
    );
  }
}

class _TopConditions extends StatelessWidget {
  final _data = const [
    ('Viral Fever', 423, AppColors.warning), ('Hypertension', 287, AppColors.danger),
    ('Diabetes', 198, AppColors.saffron), ('Malaria', 143, AppColors.patientAccent),
    ('Skin Infection', 112, AppColors.ashaAccent), ('Anemia', 98, AppColors.textLight),
  ];

  @override
  Widget build(BuildContext context) {
    final max = _data.map((d) => d.$2).reduce((a, b) => a > b ? a : b);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Top Conditions  •  YTD', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        ..._data.map((d) => Padding(padding: const EdgeInsets.only(bottom: 9), child: Row(children: [
          SizedBox(width: 120, child: Text(d.$1, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
          Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: d.$2 / max, backgroundColor: d.$3.withOpacity(0.1), valueColor: AlwaysStoppedAnimation(d.$3), minHeight: 9))),
          const SizedBox(width: 8),
          SizedBox(width: 36, child: Text('${d.$2}', style: TextStyle(fontSize: 11, color: d.$3, fontWeight: FontWeight.w700))),
        ]))),
      ]),
    );
  }
}

class _AshaPerformance extends StatelessWidget {
  final _workers = const [
    ('Sunita Devi', 'Rajgurunagar', 247, 4.8), ('Meena Patil', 'Takali', 198, 4.6),
    ('Rekha Shinde', 'Nangaon', 156, 4.2), ('Anita More', 'Shirpur', 134, 4.9),
  ];

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('ASHA Performance  •  This Month', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
      const SizedBox(height: 12),
      ..._workers.map((w) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Row(children: [
        Container(width: 36, height: 36, decoration: BoxDecoration(color: AppColors.ashaAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(10)), child: const Center(child: Text('👩‍⚕️', style: TextStyle(fontSize: 18)))),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(w.$1, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          Text('${w.$2}  •  ${w.$3} patients', style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('⭐ ${w.$4}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.warning)),
          Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: AppColors.successLt, borderRadius: BorderRadius.circular(4)), child: const Text('Active', style: TextStyle(fontSize: 9, color: AppColors.success, fontWeight: FontWeight.w700))),
        ]),
      ]))),
    ]),
  );
}

class _VertexAIInsights extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Color(0xFF1A237E), Color(0xFF283593)]),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Row(children: [Text('🤖', style: TextStyle(fontSize: 20)), SizedBox(width: 8), Text('Vertex AI Insights', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800))]),
      const SizedBox(height: 6),
      const Text('Trained on 50,000 rural India patient dataset', style: TextStyle(color: Colors.white54, fontSize: 11)),
      const SizedBox(height: 12),
      ...[
        '📈 Malaria cases trending UP 23% — pre-monsoon pattern matches historical data',
        '💊 Paracetamol shortfall predicted in 2 PHCs next week',
        '🦠 Dengue cluster risk HIGH in Rajgurunagar ward 4',
        '👁️ TB screening recommended for 12 flagged patients',
      ].map((insight) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(width: 2),
        Expanded(child: Text(insight, style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.4))),
      ]))),
      const SizedBox(height: 8),
      Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(8)), child: const Text('Model: ArogyaAI-India-v2  •  Accuracy: 89.3%  •  Last trained: Jan 2025', style: TextStyle(color: Colors.white60, fontSize: 10, fontWeight: FontWeight.w600))),
    ]),
  );
}
