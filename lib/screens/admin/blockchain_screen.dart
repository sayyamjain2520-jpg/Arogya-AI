import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';

// ═══════════════════════════════════════════════════════════════════
// BLOCKCHAIN SCREEN — Shows the hash chain for admins
// Each record shows: hash, previous hash, data type, who created it
// Only visible to ADMIN role
// ═══════════════════════════════════════════════════════════════════

class BlockchainScreen extends StatelessWidget {
  const BlockchainScreen({super.key});

  // Demo chain data
  List<_MockRecord> get _demoChain => [
    _MockRecord('0000ab3c', '0' * 16, 'P001', 'diagnosis', 'ASHA A001', '10:23 AM'),
    _MockRecord('1f2e9d4a', '0000ab3c', 'P001', 'vital', 'ASHA A001', '10:25 AM'),
    _MockRecord('8bc12e7f', '1f2e9d4a', 'P002', 'diagnosis', 'ASHA A001', '11:04 AM'),
    _MockRecord('4d8a3f1b', '8bc12e7f', 'P001', 'medicine', 'System', '11:30 AM'),
    _MockRecord('9e2c5a7d', '4d8a3f1b', 'P003', 'sos', 'Patient P003', '1:15 PM'),
    _MockRecord('3b6f8e2c', '9e2c5a7d', 'P002', 'vital', 'ASHA A002', '2:40 PM'),
  ];

  @override
  Widget build(BuildContext context) {
    final chain = _demoChain;
    final isValid = true; // Demo always valid

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0D2234), Color(0xFF1B3A4B)],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(children: [
                  Text('🔗', style: TextStyle(fontSize: 24)),
                  SizedBox(width: 8),
                  Text('Blockchain Audit Trail', style: TextStyle(
                    color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800,
                  )),
                ]),
                const SizedBox(height: 8),
                const Text('Every patient record is cryptographically chained.\nTamper-proof. Immutable. ABDM compliant.',
                  style: TextStyle(color: Colors.white60, fontSize: 12, height: 1.5),
                ),
                const SizedBox(height: 12),
                Row(children: [
                  _ChainStat('${chain.length}', 'Records', Colors.white),
                  const SizedBox(width: 16),
                  _ChainStat(isValid ? '✅ Valid' : '❌ Broken', 'Chain Status',
                    isValid ? Colors.greenAccent : Colors.redAccent),
                  const SizedBox(width: 16),
                  _ChainStat('SHA-256', 'Algorithm', Colors.white60),
                ]),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Role access explanation
          _RoleAccessCard(),

          const SizedBox(height: 16),

          // Chain visualization
          const Text('Block Chain', style: TextStyle(
            fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark,
          )),
          const SizedBox(height: 12),

          ...chain.asMap().entries.map((entry) {
            final i = entry.key;
            final record = entry.value;
            return Column(children: [
              _BlockCard(record: record, index: i, isFirst: i == 0),
              if (i < chain.length - 1)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 24),
                  child: Column(children: [
                    Container(width: 2, height: 20, color: AppColors.success.withOpacity(0.4)),
                    const Icon(Icons.arrow_downward_rounded, color: AppColors.success, size: 16),
                    Container(width: 2, height: 4, color: AppColors.success.withOpacity(0.4)),
                  ]),
                ),
            ]);
          }),

          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

class _ChainStat extends StatelessWidget {
  final String value, label;
  final Color color;
  const _ChainStat(this.value, this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(value, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w800)),
      Text(label, style: TextStyle(color: color.withOpacity(0.6), fontSize: 10)),
    ]);
  }
}

class _MockRecord {
  final String hash, prevHash, patientId, type, createdBy, time;
  const _MockRecord(this.hash, this.prevHash, this.patientId, this.type, this.createdBy, this.time);
}

class _BlockCard extends StatelessWidget {
  final _MockRecord record;
  final int index;
  final bool isFirst;
  const _BlockCard({required this.record, required this.index, required this.isFirst});

  Color get typeColor {
    switch (record.type) {
      case 'diagnosis': return AppColors.patientAccent;
      case 'vital': return AppColors.green;
      case 'medicine': return AppColors.warning;
      case 'sos': return AppColors.danger;
      default: return AppColors.ashaAccent;
    }
  }

  String get typeEmoji {
    switch (record.type) {
      case 'diagnosis': return '🩺';
      case 'vital': return '💓';
      case 'medicine': return '💊';
      case 'sos': return '🚨';
      default: return '📋';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isFirst
            ? AppColors.success.withOpacity(0.4)
            : AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Block header
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: typeColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: typeColor.withOpacity(0.3)),
              ),
              child: Row(children: [
                Text(typeEmoji, style: const TextStyle(fontSize: 12)),
                const SizedBox(width: 4),
                Text(record.type.toUpperCase(), style: TextStyle(
                  fontSize: 10, color: typeColor, fontWeight: FontWeight.w800,
                )),
              ]),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.bgMuted, borderRadius: BorderRadius.circular(6),
              ),
              child: Text('Block #${index + 1}', style: const TextStyle(
                fontSize: 10, color: AppColors.textMid, fontWeight: FontWeight.w700,
              )),
            ),
            const Spacer(),
            Text(record.time, style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
          ]),

          const SizedBox(height: 10),

          // Hash
          _HashRow('HASH', record.hash, AppColors.success),
          const SizedBox(height: 4),
          _HashRow('PREV', record.prevHash.length > 8 ? record.prevHash : '0' * 16, AppColors.textLight),

          const SizedBox(height: 8),
          Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 8),

          Row(children: [
            _MetaChip('Patient', record.patientId, AppColors.patientAccent),
            const SizedBox(width: 6),
            _MetaChip('Created by', record.createdBy, AppColors.ashaAccent),
          ]),
        ],
      ),
    );
  }
}

class _HashRow extends StatelessWidget {
  final String label, value;
  final Color color;
  const _HashRow(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
        width: 36,
        child: Text(label, style: const TextStyle(
          fontSize: 9, fontWeight: FontWeight.w800, color: AppColors.textLight, letterSpacing: 0.5,
        )),
      ),
      const SizedBox(width: 6),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.bgMuted, borderRadius: BorderRadius.circular(4),
        ),
        child: Text(value, style: TextStyle(
          fontSize: 11, fontFamily: 'monospace', color: color, fontWeight: FontWeight.w600,
          letterSpacing: 1,
        )),
      ),
      const SizedBox(width: 6),
      const Icon(Icons.verified_rounded, color: AppColors.success, size: 14),
    ]);
  }
}

class _MetaChip extends StatelessWidget {
  final String label, value;
  final Color color;
  const _MetaChip(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(children: [
        Text('$label: ', style: TextStyle(fontSize: 10, color: color.withOpacity(0.7), fontWeight: FontWeight.w600)),
        Text(value, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w800)),
      ]),
    );
  }
}

// What each role can see in the blockchain
class _RoleAccessCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.successLt,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.success.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('🔐 Role-Based Data Access', style: TextStyle(
            fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.success,
          )),
          const SizedBox(height: 8),
          _RoleAccessRow('🙏 Patient', 'Diagnosis result, medicines, follow-up advice only'),
          _RoleAccessRow('👩‍⚕️ ASHA', 'Above + vitals, urgency score, AI notes'),
          _RoleAccessRow('🏥 Admin', 'Full blockchain data + financial + outbreak analytics'),
        ],
      ),
    );
  }
}

class _RoleAccessRow extends StatelessWidget {
  final String role, access;
  const _RoleAccessRow(this.role, this.access);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(role, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
        const Text(' → ', style: TextStyle(fontSize: 12, color: AppColors.textLight)),
        Expanded(child: Text(access, style: const TextStyle(fontSize: 12, color: AppColors.textMid))),
      ]),
    );
  }
}
