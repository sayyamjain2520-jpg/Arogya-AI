import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser;
    final accent = AppTheme.accentForRole(state.role);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: ListView(
        children: [
          Container(
            decoration: BoxDecoration(gradient: state.role == UserRole.patient ? AppGradients.patient : state.role == UserRole.asha ? AppGradients.asha : AppGradients.admin),
            child: SafeArea(bottom: false, child: Padding(padding: const EdgeInsets.fromLTRB(20, 20, 20, 28), child: Row(children: [
              Container(width: 64, height: 64, decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(16)), child: Center(child: Text(user?.roleEmoji ?? '🙏', style: const TextStyle(fontSize: 32)))),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(user?.name ?? 'User', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                Text(user?.roleLabel ?? '', style: const TextStyle(color: Colors.white70, fontSize: 13)),
                Text('${user?.village ?? ''}, ${user?.district ?? ''}', style: const TextStyle(color: Colors.white60, fontSize: 11)),
                if (user?.abhaId != null) Text('ABHA: ${user!.abhaId}', style: const TextStyle(color: Colors.white60, fontSize: 11)),
                if (user?.employeeId != null) Text('ID: ${user!.employeeId}', style: const TextStyle(color: Colors.white60, fontSize: 11)),
              ])),
            ]))),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 8),
              const Text('भाषा बदलें  •  Change Language', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: AppLanguage.values.take(8).map((l) {
                final selected = l == state.language;
                return GestureDetector(
                  onTap: () => context.read<AppState>().setLanguage(l),
                  child: Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), decoration: BoxDecoration(color: selected ? accent.withOpacity(0.1) : AppColors.bgCard, borderRadius: BorderRadius.circular(20), border: Border.all(color: selected ? accent : AppColors.border)), child: Text(l.label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: selected ? accent : AppColors.textMid))),
                );
              }).toList()),
              const SizedBox(height: 20),
              const Divider(),
              _SettingTile(Icons.notifications_rounded, 'दवाई याद दिलाएं', 'Medicine Reminders', () {}),
              _SettingTile(Icons.security_rounded, 'प्राइवेसी सेटिंग', 'Privacy Settings', () {}),
              _SettingTile(Icons.share_rounded, 'रिकॉर्ड शेयर करें', 'Share Health Records', () {}),
              _SettingTile(Icons.help_rounded, 'मदद / Help', 'Help & Support', () {}),
              const Divider(),
              const SizedBox(height: 8),
              SizedBox(width: double.infinity, height: 50, child: OutlinedButton.icon(
                icon: const Icon(Icons.logout_rounded, color: AppColors.danger),
                label: const Text('लॉगआउट  •  Logout', style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w700)),
                style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.danger), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                onPressed: () { context.read<AppState>().logout(); Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false); },
              )),
              const SizedBox(height: 20),
              Center(child: Text('ArogyaAI v2.0  •  SDG 3: Good Health  🇮🇳', style: const TextStyle(fontSize: 11, color: AppColors.textLight))),
            ]),
          ),
        ],
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String hi, en;
  final VoidCallback onTap;
  const _SettingTile(this.icon, this.hi, this.en, this.onTap);

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: AppColors.textMid, size: 22),
    title: Text(hi, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
    subtitle: Text(en, style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
    trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textLight, size: 18),
    contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
    onTap: onTap,
  );
}
