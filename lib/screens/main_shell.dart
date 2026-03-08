import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

// Role-specific screens
import 'patient/patient_home.dart';
import 'patient/diagnosis_screen.dart';
import 'patient/reminders_screen.dart';
import 'patient/sos_screen.dart';
import 'asha/asha_home.dart';
import 'asha/patient_list_screen.dart';
import 'asha/village_report_screen.dart';
import 'admin/admin_home.dart';
import 'admin/analytics_screen.dart';
import 'admin/blockchain_screen.dart';
import 'shared/maps_screen.dart';
import 'shared/telemedicine_screen.dart';
import 'shared/profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with TickerProviderStateMixin {
  int _selectedIndex = 0;
  late AnimationController _fadeCtrl;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 200));
    _fade = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
  }

  @override
  void dispose() { _fadeCtrl.dispose(); super.dispose(); }

  void _onTab(int i) {
    HapticFeedback.selectionClick();
    setState(() => _selectedIndex = i);
    _fadeCtrl.reset();
    _fadeCtrl.forward();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final role = state.role ?? UserRole.patient;

    final tabs = _tabsForRole(role, context);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: _buildAppBar(state, role, context),
      body: FadeTransition(
        opacity: _fade,
        child: IndexedStack(
          index: _selectedIndex.clamp(0, tabs.length - 1),
          children: tabs.map((t) => t.screen).toList(),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(tabs, role),
    );
  }

  PreferredSizeWidget _buildAppBar(AppState state, UserRole role, BuildContext context) {
    final accent = AppTheme.accentForRole(role);
    return AppBar(
      backgroundColor: AppColors.bgCard,
      elevation: 0,
      titleSpacing: 16,
      title: Row(children: [
        Container(
          width: 34, height: 34,
          decoration: BoxDecoration(
            gradient: AppGradients.green,
            borderRadius: BorderRadius.circular(9),
          ),
          child: const Center(child: Text('🌿', style: TextStyle(fontSize: 18))),
        ),
        const SizedBox(width: 8),
        RichText(text: const TextSpan(
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          children: [
            TextSpan(text: 'Arogya', style: TextStyle(color: AppColors.textDark)),
            TextSpan(text: 'AI', style: TextStyle(color: AppColors.saffron)),
          ],
        )),
        const SizedBox(width: 8),
        // Role badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: accent.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: accent.withOpacity(0.3)),
          ),
          child: Text(state.currentUser?.roleEmoji ?? '', style: const TextStyle(fontSize: 12)),
        ),
      ]),
      actions: [
        // Offline indicator
        Consumer<AppState>(builder: (_, s, __) => s.isOffline
            ? Container(
                margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.warningLt,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.warning.withOpacity(0.4)),
                ),
                child: const Row(children: [
                  Icon(Icons.wifi_off_rounded, size: 14, color: AppColors.warning),
                  SizedBox(width: 4),
                  Text('Offline', style: TextStyle(fontSize: 11, color: AppColors.warning, fontWeight: FontWeight.w700)),
                ]),
              )
            : const SizedBox.shrink()),

        // SOS button — always visible
        GestureDetector(
          onTap: () {
            HapticFeedback.heavyImpact();
            Navigator.push(context, MaterialPageRoute(builder: (_) => const SosScreen()));
          },
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.dangerLt,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.danger.withOpacity(0.4)),
            ),
            child: const Row(children: [
              Icon(Icons.emergency_rounded, color: AppColors.danger, size: 16),
              SizedBox(width: 4),
              Text('SOS', style: TextStyle(color: AppColors.danger, fontSize: 12, fontWeight: FontWeight.w800)),
            ]),
          ),
        ),
        const SizedBox(width: 8),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Divider(height: 1, color: AppColors.divider),
      ),
    );
  }

  Widget _buildBottomNav(List<_TabItem> tabs, UserRole role) {
    final accent = AppTheme.accentForRole(role);
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgCard,
        border: Border(top: BorderSide(color: AppColors.divider)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, -2))],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(tabs.length, (i) {
              final tab = tabs[i];
              final selected = i == _selectedIndex;
              return Expanded(
                child: GestureDetector(
                  onTap: () => _onTab(i),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: selected ? accent.withOpacity(0.1) : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          selected ? tab.activeIcon : tab.icon,
                          color: selected ? accent : AppColors.textLight,
                          size: 24,
                        ),
                        const SizedBox(height: 3),
                        Text(tab.label, style: TextStyle(
                          fontSize: 10, fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                          color: selected ? accent : AppColors.textLight,
                        )),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  List<_TabItem> _tabsForRole(UserRole role, BuildContext context) {
    switch (role) {
      case UserRole.patient:
        return [
          _TabItem(Icons.home_outlined, Icons.home_rounded, 'होम', const PatientHome()),
          _TabItem(Icons.mic_none_rounded, Icons.mic_rounded, 'निदान', const DiagnosisScreen()),
          _TabItem(Icons.map_outlined, Icons.map_rounded, 'नक्शा', const MapsScreen()),
          _TabItem(Icons.notifications_none_rounded, Icons.notifications_rounded, 'दवाई', const RemindersScreen()),
          _TabItem(Icons.person_outline_rounded, Icons.person_rounded, 'प्रोफाइल', const ProfileScreen()),
        ];
      case UserRole.asha:
        return [
          _TabItem(Icons.home_outlined, Icons.home_rounded, 'होम', const AshaHome()),
          _TabItem(Icons.people_outline_rounded, Icons.people_rounded, 'मरीज', const PatientListScreen()),
          _TabItem(Icons.mic_none_rounded, Icons.mic_rounded, 'निदान', const DiagnosisScreen()),
          _TabItem(Icons.bar_chart_outlined, Icons.bar_chart_rounded, 'रिपोर्ट', const VillageReportScreen()),
          _TabItem(Icons.map_outlined, Icons.map_rounded, 'नक्शा', const MapsScreen()),
        ];
      case UserRole.admin:
        return [
          _TabItem(Icons.dashboard_outlined, Icons.dashboard_rounded, 'डैशबोर्ड', const AdminHome()),
          _TabItem(Icons.people_outline_rounded, Icons.people_rounded, 'मरीज', const PatientListScreen()),
          _TabItem(Icons.analytics_outlined, Icons.analytics_rounded, 'आँकड़े', const AnalyticsScreen()),
          _TabItem(Icons.security_outlined, Icons.security_rounded, 'Blockchain', const BlockchainScreen()),
          _TabItem(Icons.person_outline_rounded, Icons.person_rounded, 'प्रोफाइल', const ProfileScreen()),
        ];
    }
  }
}

class _TabItem {
  final IconData icon, activeIcon;
  final String label;
  final Widget screen;
  const _TabItem(this.icon, this.activeIcon, this.label, this.screen);
}
