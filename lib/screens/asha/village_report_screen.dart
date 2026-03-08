import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class VillageReportScreen extends StatelessWidget {
  const VillageReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
        Text('गाँव की रिपोर्ट', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        Text('Village Health Report', style: TextStyle(fontSize: 11, color: AppColors.textLight)),
      ]), actions: [
        TextButton.icon(icon: const Icon(Icons.upload_rounded, color: AppColors.green, size: 18), label: const Text('PHC को भेजें', style: TextStyle(color: AppColors.green, fontWeight: FontWeight.w700, fontSize: 12)), onPressed: () => _submit(context)),
      ]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _WeekSummary(),
        const SizedBox(height: 16),
        _DiseaseChart(),
        const SizedBox(height: 16),
        _VaccinationStatus(),
        const SizedBox(height: 16),
        _OutbreakRisk(),
        const SizedBox(height: 80),
      ]),
    );
  }

  void _submit(BuildContext context) => ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('✅ Report submitted to Rajgurunagar PHC'), backgroundColor: AppColors.success),
  );
}

class _WeekSummary extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(gradient: AppGradients.asha, borderRadius: BorderRadius.circular(16)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('इस हफ्ते का सारांश  •  Weekly Summary', style: TextStyle(color: Colors.white70, fontSize: 12)),
      const SizedBox(height: 10),
      Row(children: const [
        Expanded(child: _StatBox('47', 'विज़िट\nVisits')),
        Expanded(child: _StatBox('12', 'नए मरीज\nNew')),
        Expanded(child: _StatBox('3', 'हाई अर्जेंसी\nUrgent')),
        Expanded(child: _StatBox('8', 'टीके\nVaccines')),
      ]),
    ]),
  );
}

class _StatBox extends StatelessWidget {
  final String value, label;
  const _StatBox(this.value, this.label);
  @override
  Widget build(BuildContext context) => Column(children: [
    Text(value, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
    Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white60, fontSize: 10)),
  ]);
}

class _DiseaseChart extends StatelessWidget {
  final _data = const [
    ('Viral Fever', 18, AppColors.warning), ('Hypertension', 9, AppColors.danger), ('Skin Infection', 7, AppColors.ashaAccent),
    ('Malaria', 5, AppColors.patientAccent), ('Anemia', 4, AppColors.saffron), ('Others', 4, AppColors.textLight),
  ];

  @override
  Widget build(BuildContext context) {
    final total = _data.map((d) => d.$2).reduce((a, b) => a + b);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('रोग वितरण  •  Disease Distribution', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        ..._data.map((d) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Column(children: [
            Row(children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: d.$3, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Expanded(child: Text(d.$1, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
              Text('${d.$2} cases', style: TextStyle(fontSize: 12, color: d.$3, fontWeight: FontWeight.w700)),
              const SizedBox(width: 8),
              Text('${(d.$2 * 100 / total).round()}%', style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
            ]),
            const SizedBox(height: 4),
            ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: d.$2 / total, backgroundColor: d.$3.withOpacity(0.1), valueColor: AlwaysStoppedAnimation(d.$3), minHeight: 7)),
          ]),
        )),
      ]),
    );
  }
}

class _VaccinationStatus extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('टीकाकरण  •  Vaccination Coverage', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
      const SizedBox(height: 12),
      ...[('BCG', 94, AppColors.success), ('Polio', 88, AppColors.success), ('MMR', 76, AppColors.warning), ('COVID Booster', 58, AppColors.danger)].map((v) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(children: [
          SizedBox(width: 100, child: Text(v.$1, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
          Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: v.$2 / 100, backgroundColor: v.$3.withOpacity(0.1), valueColor: AlwaysStoppedAnimation(v.$3), minHeight: 10))),
          const SizedBox(width: 8),
          Text('${v.$2}%', style: TextStyle(fontSize: 12, color: v.$3, fontWeight: FontWeight.w700)),
        ]),
      )),
    ]),
  );
}

class _OutbreakRisk extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: AppColors.warningLt, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.warning.withOpacity(0.3))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Row(children: [Text('🦠', style: TextStyle(fontSize: 18)), SizedBox(width: 8), Text('AI Outbreak Risk', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.warning))]),
      const SizedBox(height: 8),
      const Text('Dengue risk MODERATE in your area. 5 fever cases in last 3 days. Consider vector control drive and fever camp.', style: TextStyle(fontSize: 13, color: AppColors.textDark, height: 1.4)),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(child: GestureDetector(onTap: () {}, child: Container(padding: const EdgeInsets.symmetric(vertical: 10), decoration: BoxDecoration(color: AppColors.warning, borderRadius: BorderRadius.circular(8)), child: const Center(child: Text('📢 Alert PHC', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)))))),
        const SizedBox(width: 8),
        Expanded(child: GestureDetector(onTap: () {}, child: Container(padding: const EdgeInsets.symmetric(vertical: 10), decoration: BoxDecoration(border: Border.all(color: AppColors.warning), borderRadius: BorderRadius.circular(8)), child: const Center(child: Text('📋 View Details', style: TextStyle(color: AppColors.warning, fontWeight: FontWeight.w700, fontSize: 13)))))),
      ]),
    ]),
  );
}
