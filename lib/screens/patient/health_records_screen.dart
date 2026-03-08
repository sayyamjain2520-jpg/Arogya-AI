import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';

class HealthRecordsScreen extends StatelessWidget {
  const HealthRecordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final role = state.role ?? UserRole.patient;
    final chain = state.chain;
    final history = state.diagnosisHistory;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('स्वास्थ्य रिकॉर्ड', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          Text('Health Records', style: TextStyle(fontSize: 11, color: AppColors.textLight)),
        ]),
        actions: [
          Container(margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 12), padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: AppColors.successLt, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.success.withOpacity(0.3))),
            child: const Row(children: [Icon(Icons.link_rounded, color: AppColors.success, size: 14), SizedBox(width: 4), Text('Blockchain', style: TextStyle(fontSize: 11, color: AppColors.success, fontWeight: FontWeight.w700))])),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ABHA Card
          _AbhaCard(user: state.currentUser),
          const SizedBox(height: 16),

          // Chain integrity
          _ChainStatus(verified: state.verifyChain(), count: chain.length),
          const SizedBox(height: 16),

          // Recent diagnoses from session
          if (history.isNotEmpty) ...[
            const _Label('हाल के निदान  •  Recent Diagnoses'),
            const SizedBox(height: 10),
            ...history.map((d) => _DiagnosisHistoryCard(result: d, role: role)),
            const SizedBox(height: 14),
          ],

          // Blockchain records
          if (chain.isNotEmpty) ...[
            const _Label('Blockchain रिकॉर्ड  •  Verified Records'),
            const SizedBox(height: 10),
            ...chain.reversed.take(10).map((rec) => _BlockCard(record: rec, role: role)),
          ],

          if (chain.isEmpty && history.isEmpty)
            _EmptyRecords(),

          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

class _AbhaCard extends StatelessWidget {
  final AppUser? user;
  const _AbhaCard({required this.user});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Color(0xFF1B3A4B), Color(0xFF0D2234)]),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('ABHA Health Card  🇮🇳', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Text(user?.name ?? 'Patient', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
        Text(user?.abhaId ?? '—', style: const TextStyle(color: Colors.white60, fontSize: 13, letterSpacing: 2, fontFamily: 'monospace')),
        const SizedBox(height: 8),
        Row(children: [
          const Icon(Icons.verified_rounded, color: Colors.greenAccent, size: 14),
          const SizedBox(width: 4),
          const Text('Blockchain Verified  •  ABDM Linked', style: TextStyle(color: Colors.greenAccent, fontSize: 11, fontWeight: FontWeight.w600)),
        ]),
      ])),
      Container(width: 56, height: 56, decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: const Center(child: Text('🏥', style: TextStyle(fontSize: 28)))),
    ]),
  );
}

class _ChainStatus extends StatelessWidget {
  final bool verified;
  final int count;
  const _ChainStatus({required this.verified, required this.count});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: verified ? AppColors.successLt : AppColors.dangerLt, borderRadius: BorderRadius.circular(12), border: Border.all(color: (verified ? AppColors.success : AppColors.danger).withOpacity(0.3))),
    child: Row(children: [
      Icon(verified ? Icons.verified_rounded : Icons.warning_rounded, color: verified ? AppColors.success : AppColors.danger, size: 20),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(verified ? 'Chain Integrity: VERIFIED ✅' : 'Chain BROKEN ❌', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: verified ? AppColors.success : AppColors.danger)),
        Text('$count records  •  All tamper-proof', style: const TextStyle(fontSize: 11, color: AppColors.textMid)),
      ])),
    ]),
  );
}

class _DiagnosisHistoryCard extends StatelessWidget {
  final DiagnosisResult result;
  final UserRole role;
  const _DiagnosisHistoryCard({required this.result, required this.role});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(14), border: Border.all(color: result.severityColor.withOpacity(0.2))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Text(result.severityEmoji, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 8),
        Expanded(child: Text(result.condition, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700))),
        Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: result.severityColor.withOpacity(0.1), borderRadius: BorderRadius.circular(6)), child: Text(result.severityLabel, style: TextStyle(fontSize: 10, color: result.severityColor, fontWeight: FontWeight.w800))),
      ]),
      const SizedBox(height: 6),
      Text(result.recommendation, style: const TextStyle(fontSize: 12, color: AppColors.textMid, height: 1.4), maxLines: 2, overflow: TextOverflow.ellipsis),
      const SizedBox(height: 4),
      Row(children: [
        const Icon(Icons.link_rounded, size: 12, color: AppColors.success),
        const SizedBox(width: 4),
        Text(_fmt(result.timestamp), style: const TextStyle(fontSize: 10, color: AppColors.textLight)),
        if (role != UserRole.patient) ...[
          const Spacer(),
          Text('${result.confidence}% confidence', style: TextStyle(fontSize: 10, color: result.severityColor, fontWeight: FontWeight.w600)),
        ],
      ]),
    ]),
  );

  String _fmt(DateTime dt) => '${dt.day}/${dt.month}/${dt.year}  ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
}

class _BlockCard extends StatelessWidget {
  final BlockchainRecord record;
  final UserRole role;
  const _BlockCard({required this.record, required this.role});

  @override
  Widget build(BuildContext context) {
    final data = record.filterForRole(role);
    final typeColor = record.recordType == 'diagnosis' ? AppColors.patientAccent : record.recordType == 'sos' ? AppColors.danger : AppColors.green;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: typeColor.withOpacity(0.1), borderRadius: BorderRadius.circular(6)), child: Text(record.recordType.toUpperCase(), style: TextStyle(fontSize: 10, color: typeColor, fontWeight: FontWeight.w800))),
          const SizedBox(width: 8),
          Text(record.hash, style: const TextStyle(fontSize: 10, color: AppColors.textLight, fontFamily: 'monospace')),
          const Spacer(),
          const Icon(Icons.verified_rounded, color: AppColors.success, size: 14),
        ]),
        const SizedBox(height: 6),
        if (data['condition'] != null) Text('${data['condition']}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        if (data['advice'] != null) Text('${data['advice']}', style: const TextStyle(fontSize: 11, color: AppColors.textMid, height: 1.3), maxLines: 2, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 4),
        Text('By: ${record.createdBy}  •  ${record.timestamp.day}/${record.timestamp.month}/${record.timestamp.year}', style: const TextStyle(fontSize: 10, color: AppColors.textLight)),
      ]),
    );
  }
}

class _EmptyRecords extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(40), child: Column(children: const [
    Text('📋', style: TextStyle(fontSize: 48)),
    SizedBox(height: 12),
    Text('कोई रिकॉर्ड नहीं  •  No records yet', textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: AppColors.textLight, height: 1.5)),
    SizedBox(height: 8),
    Text('AI से निदान करने पर records यहाँ आएंगे\nDiagnose with AI to create records', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: AppColors.textLight, height: 1.5)),
  ])));
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);
  @override
  Widget build(BuildContext context) => Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textDark));
}
