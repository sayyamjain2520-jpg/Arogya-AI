import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class TelemedicineScreen extends StatefulWidget {
  const TelemedicineScreen({super.key});
  @override State<TelemedicineScreen> createState() => _State();
}
class _State extends State<TelemedicineScreen> {
  bool _inCall = false;
  int _queuePos = 3;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
        Text('डॉक्टर से बात', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        Text('Telemedicine', style: TextStyle(fontSize: 11, color: AppColors.textLight)),
      ])),
      body: _inCall ? _CallScreen(onEnd: () => setState(() => _inCall = false)) : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF00695C), Color(0xFF00897B)]), borderRadius: BorderRadius.circular(16)), child: Column(children: [
            const Text('📹', style: TextStyle(fontSize: 40)),
            const SizedBox(height: 8),
            const Text('वीडियो कंसल्टेशन', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
            const Text('Video Consultation', style: TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 10),
            Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(8)), child: Text('Queue Position: $_queuePos  •  Wait ~${_queuePos * 5} min', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600))),
          ])),
          const SizedBox(height: 16),
          const Text('उपलब्ध डॉक्टर  •  Available Doctors', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          ...[('Dr. Ramesh Gupta', 'General Medicine', '⭐ 4.8', true), ('Dr. Priya Shah', 'Pediatrics', '⭐ 4.9', true), ('Dr. Anil Kumar', 'Internal Medicine', '⭐ 4.7', false)].map((d) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
            child: Row(children: [
              Container(width: 44, height: 44, decoration: BoxDecoration(color: const Color(0xFF00897B).withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: const Center(child: Text('👨‍⚕️', style: TextStyle(fontSize: 22)))),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(d.$1, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                Text('${d.$2}  •  ${d.$3}', style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
              ])),
              Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: d.$4 ? AppColors.successLt : AppColors.bgMuted, borderRadius: BorderRadius.circular(8)), child: Text(d.$4 ? '🟢 Online' : '⚪ Away', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: d.$4 ? AppColors.success : AppColors.textLight))),
              const SizedBox(width: 8),
              GestureDetector(onTap: d.$4 ? () => setState(() => _inCall = true) : null, child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: d.$4 ? const Color(0xFF00897B) : AppColors.border, borderRadius: BorderRadius.circular(8)), child: Text('Call', style: TextStyle(color: d.$4 ? Colors.white : AppColors.textLight, fontSize: 12, fontWeight: FontWeight.w700)))),
            ]),
          )),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

class _CallScreen extends StatelessWidget {
  final VoidCallback onEnd;
  const _CallScreen({required this.onEnd});
  @override
  Widget build(BuildContext context) => Container(
    color: const Color(0xFF1A1A2E),
    child: SafeArea(child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      const Padding(padding: EdgeInsets.all(20), child: Column(children: [
        Text('Dr. Ramesh Gupta', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
        Text('General Medicine  •  Connected', style: TextStyle(color: Colors.white60, fontSize: 13)),
        SizedBox(height: 8),
        Text('00:02:34', style: TextStyle(color: Colors.greenAccent, fontSize: 18, fontWeight: FontWeight.w700)),
      ])),
      const Text('👨‍⚕️', style: TextStyle(fontSize: 80)),
      Padding(padding: const EdgeInsets.all(32), child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
        _CallBtn(Icons.mic_off_rounded, 'Mute', Colors.grey, () {}),
        _CallBtn(Icons.call_end_rounded, 'End', Colors.red, onEnd),
        _CallBtn(Icons.camera_alt_rounded, 'Camera', Colors.blue, () {}),
      ])),
    ])),
  );
}
class _CallBtn extends StatelessWidget {
  final IconData icon; final String label; final Color color; final VoidCallback onTap;
  const _CallBtn(this.icon, this.label, this.color, this.onTap);
  @override
  Widget build(BuildContext context) => GestureDetector(onTap: onTap, child: Column(children: [
    Container(width: 60, height: 60, decoration: BoxDecoration(color: color, shape: BoxShape.circle), child: Icon(icon, color: Colors.white, size: 28)),
    const SizedBox(height: 6),
    Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
  ]));
}
