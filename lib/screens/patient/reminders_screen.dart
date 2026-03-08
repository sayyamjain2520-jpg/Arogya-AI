import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reminders = context.watch<AppState>().reminders;
    final active = reminders.where((r) => r.isActive && !r.isComplete).toList();
    final done = reminders.where((r) => r.isComplete || !r.isActive).toList();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('दवाई की याद', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          Text('Medicine Reminders', style: TextStyle(fontSize: 11, color: AppColors.textLight)),
        ]),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildTodayBanner(context, active),
          const SizedBox(height: 20),
          if (active.isNotEmpty) ...[
            _label('सक्रिय दवाइयाँ (${active.length})', 'Active Medicines'),
            const SizedBox(height: 10),
            ...active.map((r) => _ReminderCard(r: r)),
            const SizedBox(height: 10),
          ],
          if (done.isNotEmpty) ...[
            _label('पूर्ण / बंद', 'Completed / Off'),
            const SizedBox(height: 8),
            ...done.map((r) => Opacity(opacity: 0.5, child: _ReminderCard(r: r))),
          ],
          if (reminders.isEmpty) _emptyState(),
          const SizedBox(height: 100),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addDialog(context),
        backgroundColor: AppColors.warning,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('दवाई जोड़ें', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _buildTodayBanner(BuildContext context, List<MedicineReminder> active) {
    final now = TimeOfDay.now();
    int taken = 0, total = 0;
    for (final r in active) {
      for (final t in r.times) { total++; if (t.hour < now.hour || (t.hour == now.hour && t.minute <= now.minute)) taken++; }
    }
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFFF8F00), Color(0xFFF9A825)]), borderRadius: BorderRadius.circular(16)),
      child: Row(children: [
        const Text('💊', style: TextStyle(fontSize: 32)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('आज: $taken/$total doses ली', style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
          ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: total == 0 ? 0 : taken/total, backgroundColor: Colors.white30, valueColor: const AlwaysStoppedAnimation(Colors.white), minHeight: 8)),
        ])),
      ]),
    );
  }

  Widget _label(String hi, String en) => Row(children: [
    Text(hi, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textDark)),
    const SizedBox(width: 6),
    Text(en, style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
  ]);

  Widget _emptyState() => Center(child: Padding(padding: const EdgeInsets.all(40), child: Column(children: const [
    Text('💊', style: TextStyle(fontSize: 56)),
    SizedBox(height: 12),
    Text('कोई दवाई नहीं\nNo medicines added', textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: AppColors.textLight, height: 1.5)),
  ])));

  void _addDialog(BuildContext context) {
    final nc = TextEditingController(), dc = TextEditingController();
    int days = 5;
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent, builder: (_) => StatefulBuilder(builder: (ctx, ss) => Container(
      decoration: const BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
        const SizedBox(height: 16),
        const Text('नई दवाई जोड़ें  •  Add Medicine', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        TextField(controller: nc, decoration: const InputDecoration(labelText: 'दवाई का नाम  •  Medicine Name', prefixIcon: Icon(Icons.medication_rounded))),
        const SizedBox(height: 10),
        TextField(controller: dc, decoration: const InputDecoration(labelText: 'खुराक  •  Dose e.g. 500mg', prefixIcon: Icon(Icons.scale_rounded))),
        const SizedBox(height: 12),
        Row(children: [
          const Text('दिन  •  Days: ', style: TextStyle(fontWeight: FontWeight.w600)),
          Expanded(child: Slider(value: days.toDouble(), min: 1, max: 60, divisions: 59, activeColor: AppColors.warning, label: '$days', onChanged: (v) => ss(() => days = v.round()))),
          Text('$days', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.warning)),
        ]),
        const SizedBox(height: 12),
        SizedBox(width: double.infinity, height: 50, child: ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.warning),
          onPressed: () {
            if (nc.text.isEmpty) return;
            context.read<AppState>().addReminder(MedicineReminder(id: 'R-${DateTime.now().millisecondsSinceEpoch}', medicineName: nc.text, dose: dc.text.isEmpty ? '1 tablet' : dc.text, times: const [TimeOfDay(hour: 8, minute: 0), TimeOfDay(hour: 20, minute: 0)], durationDays: days, startDate: DateTime.now()));
            Navigator.pop(context);
          },
          child: const Text('सहेजें  •  Save', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
        )),
      ]),
    )));
  }
}

class _ReminderCard extends StatelessWidget {
  final MedicineReminder r;
  const _ReminderCard({required this.r});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.warning.withOpacity(0.25))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 40, height: 40, decoration: BoxDecoration(color: AppColors.warningLt, borderRadius: BorderRadius.circular(10)), child: const Center(child: Text('💊', style: TextStyle(fontSize: 20)))),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.medicineName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
            Text('${r.dose}  •  ${r.times.length}x daily  •  ${r.daysRemaining} days left', style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
          ])),
          GestureDetector(
            onTap: () { HapticFeedback.lightImpact(); context.read<AppState>().toggleReminder(r.id); },
            child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: r.isActive ? AppColors.successLt : AppColors.bgMuted, borderRadius: BorderRadius.circular(8), border: Border.all(color: r.isActive ? AppColors.success : AppColors.border)), child: Text(r.isActive ? 'ON' : 'OFF', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: r.isActive ? AppColors.success : AppColors.textLight))),
          ),
        ]),
        const SizedBox(height: 8),
        ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: r.progress, backgroundColor: AppColors.warningLt, valueColor: const AlwaysStoppedAnimation(AppColors.warning), minHeight: 6)),
        const SizedBox(height: 6),
        Wrap(spacing: 6, children: r.times.map((t) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(color: AppColors.warning.withOpacity(0.08), borderRadius: BorderRadius.circular(6), border: Border.all(color: AppColors.warning.withOpacity(0.2))),
          child: Text(t.format(context), style: const TextStyle(fontSize: 11, color: AppColors.warning, fontWeight: FontWeight.w600)),
        )).toList()),
      ]),
    );
  }
}
