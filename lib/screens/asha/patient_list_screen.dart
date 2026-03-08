import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../patient/diagnosis_screen.dart';

class PatientListScreen extends StatefulWidget {
  const PatientListScreen({super.key});
  @override State<PatientListScreen> createState() => _State();
}
class _State extends State<PatientListScreen> {
  final _search = TextEditingController();
  String _filter = 'All';
  List<Patient> get _patients {
    var p = Patient.sampleList;
    if (_search.text.isNotEmpty) p = p.where((pt) => pt.name.toLowerCase().contains(_search.text.toLowerCase()) || pt.village.toLowerCase().contains(_search.text.toLowerCase())).toList();
    if (_filter == 'Critical') p = p.where((pt) => pt.lastUrgency == UrgencyLevel.critical || pt.lastUrgency == UrgencyLevel.high).toList();
    if (_filter == 'Chronic') p = p.where((pt) => pt.chronicConditions.isNotEmpty).toList();
    return p;
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _patients;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('मरीजों की सूची', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          Text('Patient List', style: TextStyle(fontSize: 11, color: AppColors.textLight)),
        ]),
        actions: [
          IconButton(icon: const Icon(Icons.person_add_rounded), onPressed: () => _addPatientSheet(context), tooltip: 'Add Patient'),
        ],
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: Column(children: [
            TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(hintText: 'नाम या गाँव खोजें  •  Search name/village', prefixIcon: const Icon(Icons.search_rounded), suffixIcon: _search.text.isNotEmpty ? IconButton(icon: const Icon(Icons.clear_rounded), onPressed: () { _search.clear(); setState(() {}); }) : null),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: ['All', 'Critical', 'Chronic'].map((f) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => setState(() => _filter = f),
                child: Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7), decoration: BoxDecoration(color: _filter == f ? AppColors.ashaAccent : AppColors.bgCard, borderRadius: BorderRadius.circular(20), border: Border.all(color: _filter == f ? AppColors.ashaAccent : AppColors.border)), child: Text(f, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _filter == f ? Colors.white : AppColors.textMid))),
              ),
            )).toList())),
          ]),
        ),
        const SizedBox(height: 6),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Row(children: [
          Text('${filtered.length} मरीज', style: const TextStyle(fontSize: 12, color: AppColors.textLight, fontWeight: FontWeight.w600)),
        ])),
        Expanded(child: filtered.isEmpty
          ? const Center(child: Text('कोई मरीज नहीं मिला  •  No patients found', style: TextStyle(color: AppColors.textLight)))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _PatientTile(patient: filtered[i]),
            )),
      ]),
    );
  }

  void _addPatientSheet(BuildContext context) {
    final nc = TextEditingController(), pc = TextEditingController(), vc = TextEditingController();
    int age = 30; String gender = 'Male';
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent, builder: (_) => StatefulBuilder(builder: (ctx, ss) => Container(
      decoration: const BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
        const SizedBox(height: 12),
        const Text('नया मरीज जोड़ें  •  Register Patient', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        TextField(controller: nc, decoration: const InputDecoration(labelText: 'नाम  •  Full Name', prefixIcon: Icon(Icons.person_rounded))),
        const SizedBox(height: 8),
        TextField(controller: pc, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'मोबाइल  •  Phone', prefixIcon: Icon(Icons.phone_rounded))),
        const SizedBox(height: 8),
        TextField(controller: vc, decoration: const InputDecoration(labelText: 'गाँव  •  Village', prefixIcon: Icon(Icons.location_on_rounded))),
        const SizedBox(height: 8),
        Row(children: [
          const Text('उम्र  •  Age: ', style: TextStyle(fontWeight: FontWeight.w600)),
          Expanded(child: Slider(value: age.toDouble(), min: 1, max: 100, activeColor: AppColors.ashaAccent, label: '$age', onChanged: (v) => ss(() => age = v.round()))),
          Text('$age', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ashaAccent)),
        ]),
        Row(children: ['Male', 'Female', 'Other'].map((g) => Expanded(child: Padding(padding: const EdgeInsets.only(right: 6), child: GestureDetector(
          onTap: () => ss(() => gender = g),
          child: Container(padding: const EdgeInsets.symmetric(vertical: 10), decoration: BoxDecoration(color: gender == g ? AppColors.ashaAccent.withOpacity(0.1) : AppColors.bgMuted, borderRadius: BorderRadius.circular(8), border: Border.all(color: gender == g ? AppColors.ashaAccent : AppColors.border)), child: Center(child: Text(g, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: gender == g ? AppColors.ashaAccent : AppColors.textMid)))),
        )))).toList()),
        const SizedBox(height: 14),
        SizedBox(width: double.infinity, height: 50, child: ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.ashaAccent),
          onPressed: () { if (nc.text.isEmpty) return; Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${nc.text} registered ✅'), backgroundColor: AppColors.success)); },
          child: const Text('रजिस्टर करें  •  Register', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        )),
      ]),
    )));
  }
}

class _PatientTile extends StatelessWidget {
  final Patient patient;
  const _PatientTile({required this.patient});

  @override
  Widget build(BuildContext context) {
    final urgency = patient.lastUrgency;
    final urgColor = urgency?.color ?? AppColors.textLight;
    return GestureDetector(
      onTap: () => _showDetail(context),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(14), border: Border.all(color: urgency == UrgencyLevel.critical ? AppColors.danger.withOpacity(0.4) : AppColors.border)),
        child: Row(children: [
          Container(width: 42, height: 42, decoration: BoxDecoration(color: urgColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: Center(child: Text(patient.gender == 'Male' ? '👨' : '👩', style: const TextStyle(fontSize: 22)))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(patient.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(width: 6),
              Text('${patient.age}y  ${patient.gender[0]}', style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
            ]),
            Text('${patient.village}  •  ${patient.lastDiagnosis ?? 'No diagnosis yet'}', style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
            if (patient.chronicConditions.isNotEmpty) Wrap(spacing: 4, children: patient.chronicConditions.map((c) => Container(margin: const EdgeInsets.only(top: 4), padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: AppColors.warningLt, borderRadius: BorderRadius.circular(4)), child: Text(c, style: const TextStyle(fontSize: 9, color: AppColors.warning, fontWeight: FontWeight.w700)))).toList()),
          ])),
          if (urgency != null) Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: urgColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: urgColor.withOpacity(0.3))), child: Text(urgency.emoji, style: const TextStyle(fontSize: 16))),
        ]),
      ),
    );
  }

  void _showDetail(BuildContext context) => showModalBottomSheet(
    context: context, backgroundColor: Colors.transparent,
    builder: (_) => Container(
      decoration: const BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          Text(patient.gender == 'Male' ? '👨' : '👩', style: const TextStyle(fontSize: 40)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(patient.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            Text('${patient.age}y  •  ${patient.village}  •  ${patient.bloodGroup}', style: const TextStyle(fontSize: 13, color: AppColors.textLight)),
            if (patient.abhaId.isNotEmpty) Text('ABHA: ${patient.abhaId}', style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
          ])),
        ]),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: ElevatedButton.icon(icon: const Icon(Icons.mic_rounded, size: 18), label: const Text('निदान'), onPressed: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => const DiagnosisScreen())); }, style: ElevatedButton.styleFrom(backgroundColor: AppColors.ashaAccent))),
          const SizedBox(width: 10),
          Expanded(child: OutlinedButton.icon(icon: const Icon(Icons.phone_rounded, size: 18), label: Text(patient.phone.isEmpty ? 'No phone' : 'Call'), onPressed: () {}, style: OutlinedButton.styleFrom(foregroundColor: AppColors.ashaAccent, side: const BorderSide(color: AppColors.ashaAccent)))),
        ]),
        const SizedBox(height: 8),
        if (patient.chronicConditions.isNotEmpty) Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: AppColors.warningLt, borderRadius: BorderRadius.circular(10)), child: Text('Chronic: ${patient.chronicConditions.join(', ')}', style: const TextStyle(fontSize: 13, color: AppColors.warning, fontWeight: FontWeight.w600))),
      ]),
    ),
  );
}
