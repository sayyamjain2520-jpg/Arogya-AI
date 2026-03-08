// All screens now have full implementations.
// This file kept only for SOS screen which is shared.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_theme.dart';

class SosScreen extends StatefulWidget {
  const SosScreen({super.key});
  @override State<SosScreen> createState() => _SosState();
}

class _SosState extends State<SosScreen> with TickerProviderStateMixin {
  bool _sent = false;
  late AnimationController _pulseCtrl;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
    _pulse = Tween<double>(begin: 1.0, end: 1.12).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }
  @override void dispose() { _pulseCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _sent ? const Color(0xFFF0FFF4) : AppColors.bg,
      appBar: AppBar(
        title: Text(_sent ? 'SOS भेजा गया! ✅' : 'Emergency SOS 🚨'),
        backgroundColor: _sent ? AppColors.success : AppColors.bgCard,
        foregroundColor: _sent ? Colors.white : AppColors.textDark,
      ),
      body: _sent ? _SentScreen() : Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: AppColors.dangerLt, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.danger.withOpacity(0.3))),
            child: Column(children: [
              const Text('आपातकाल में यह बटन दबाएं\nPress in an emergency', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: AppColors.textMid, height: 1.5)),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () { HapticFeedback.heavyImpact(); setState(() => _sent = true); },
                child: ScaleTransition(scale: _pulse, child: Container(
                  width: 150, height: 150,
                  decoration: BoxDecoration(color: AppColors.danger, shape: BoxShape.circle, boxShadow: [BoxShadow(color: AppColors.danger.withOpacity(0.4), blurRadius: 32, spreadRadius: 8)]),
                  child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.emergency_rounded, color: Colors.white, size: 52),
                    Text('SOS', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                  ]),
                )),
              ),
              const SizedBox(height: 16),
              const Text('• GPS location sent to ambulance\n• ASHA worker alerted\n• Family SMS sent automatically', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: AppColors.textMid, height: 1.7)),
            ]),
          ),
          const SizedBox(height: 20),
          Row(children: const [
            Expanded(child: _EmergencyBtn('108', 'Ambulance', '🚑', AppColors.danger)),
            SizedBox(width: 12),
            Expanded(child: _EmergencyBtn('104', 'Health Helpline', '☎️', AppColors.patientAccent)),
            SizedBox(width: 12),
            Expanded(child: _EmergencyBtn('112', 'Police', '🚔', AppColors.ashaAccent)),
          ]),
        ]),
      ),
    );
  }
}

class _SentScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Text('✅', style: TextStyle(fontSize: 64)),
      const SizedBox(height: 16),
      const Text('SOS भेजा गया!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.success)),
      const Text('SOS Successfully Sent', style: TextStyle(fontSize: 14, color: AppColors.textLight)),
      const SizedBox(height: 20),
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.successLt, borderRadius: BorderRadius.circular(14)), child: Column(children: const [
        _StatusRow('🚑', 'Ambulance dispatched', 'ETA: 12-15 minutes'),
        SizedBox(height: 8),
        _StatusRow('👩‍⚕️', 'ASHA Sunita Devi alerted', 'Location shared'),
        SizedBox(height: 8),
        _StatusRow('📱', 'SMS sent to family', '+91 98765 43210'),
        SizedBox(height: 8),
        _StatusRow('📍', 'GPS: Rajgurunagar', 'Live tracking ON'),
      ])),
      const SizedBox(height: 20),
      SizedBox(width: double.infinity, height: 50, child: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
        onPressed: () => Navigator.pop(context),
        child: const Text('बंद करें  •  Close', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      )),
    ]),
  );
}

class _StatusRow extends StatelessWidget {
  final String emoji, title, sub;
  const _StatusRow(this.emoji, this.title, this.sub);
  @override
  Widget build(BuildContext context) => Row(children: [
    Text(emoji, style: const TextStyle(fontSize: 18)),
    const SizedBox(width: 10),
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.success)),
      Text(sub, style: const TextStyle(fontSize: 11, color: AppColors.textMid)),
    ]),
  ]);
}

class _EmergencyBtn extends StatelessWidget {
  final String number, label, emoji;
  final Color color;
  const _EmergencyBtn(this.number, this.label, this.emoji, this.color);
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () { HapticFeedback.mediumImpact(); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Calling $number...'), backgroundColor: color)); },
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withOpacity(0.3))),
      child: Column(children: [
        Text(emoji, style: const TextStyle(fontSize: 22)),
        const SizedBox(height: 4),
        Text(number, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: color)),
        Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: AppColors.textMid)),
      ]),
    ),
  );
}
