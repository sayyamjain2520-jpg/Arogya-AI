import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_theme.dart';

class MapsScreen extends StatefulWidget {
  const MapsScreen({super.key});
  @override State<MapsScreen> createState() => _State();
}

class _State extends State<MapsScreen> {
  String _selected = 'All';

  final _places = [
    _Place('Rajgurunagar PHC', '0.8 km', 'Primary Health Centre', '📍', true, '02135-234567', 'PHC'),
    _Place('Sahyadri Hospital', '4.2 km', 'Private Hospital — 24/7', '🏥', true, '020-12345678', 'Hospital'),
    _Place('Jan Aushadhi', '1.1 km', 'Generic medicines pharmacy', '💊', true, '9876543210', 'Pharmacy'),
    _Place('District Hospital Pune', '18 km', 'Govt District Hospital', '🏥', false, '020-26112500', 'Hospital'),
    _Place('Lifeline Pharmacy', '2.3 km', 'Open till 10 PM', '💊', true, '9876500001', 'Pharmacy'),
    _Place('Nangaon Sub-Centre', '5.6 km', 'ANM Sub-Health Centre', '📍', false, '02135-235678', 'PHC'),
  ];

  List<_Place> get _filtered => _selected == 'All' ? _places : _places.where((p) => p.type == _selected).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('नजदीकी स्वास्थ्य केंद्र', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          Text('Find Nearest PHC / Hospital', style: TextStyle(fontSize: 11, color: AppColors.textLight)),
        ]),
      ),
      body: Column(children: [
        // Simulated Map placeholder
        Container(
          height: 180,
          decoration: const BoxDecoration(color: Color(0xFFE8F5E9)),
          child: Stack(children: [
            Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.map_rounded, size: 48, color: AppColors.green),
              const SizedBox(height: 8),
              const Text('Google Maps', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.green)),
              const Text('Add google_maps_flutter + API key to enable live map', style: TextStyle(fontSize: 11, color: AppColors.textMid)),
            ])),
            Positioned(top: 12, right: 12, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(8), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)]),
              child: const Row(children: [Icon(Icons.my_location_rounded, size: 14, color: AppColors.green), SizedBox(width: 4), Text('My Location', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600))]),
            )),
          ]),
        ),

        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: Row(children: const [
            Icon(Icons.location_on_rounded, color: AppColors.danger, size: 16),
            SizedBox(width: 4),
            Text('Rajgurunagar, Pune  •  GPS Active', style: TextStyle(fontSize: 12, color: AppColors.textMid, fontWeight: FontWeight.w600)),
          ]),
        ),

        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: ['All', 'PHC', 'Hospital', 'Pharmacy'].map((f) => Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(onTap: () => setState(() => _selected = f), child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(color: _selected == f ? AppColors.green : AppColors.bgCard, borderRadius: BorderRadius.circular(20), border: Border.all(color: _selected == f ? AppColors.green : AppColors.border)),
              child: Text(f, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _selected == f ? Colors.white : AppColors.textMid)),
            )),
          )).toList())),
        ),

        Expanded(child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: _filtered.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, i) => _PlaceTile(place: _filtered[i]),
        )),
      ]),
    );
  }
}

class _Place {
  final String name, distance, desc, emoji, phone, type;
  final bool isOpen;
  const _Place(this.name, this.distance, this.desc, this.emoji, this.isOpen, this.phone, this.type);
}

class _PlaceTile extends StatelessWidget {
  final _Place place;
  const _PlaceTile({required this.place});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
    child: Row(children: [
      Container(width: 44, height: 44, decoration: BoxDecoration(color: AppColors.successLt, borderRadius: BorderRadius.circular(12)), child: Center(child: Text(place.emoji, style: const TextStyle(fontSize: 22)))),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(place.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          const SizedBox(width: 6),
          Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2), decoration: BoxDecoration(color: place.isOpen ? AppColors.successLt : AppColors.bgMuted, borderRadius: BorderRadius.circular(4)), child: Text(place.isOpen ? 'Open' : 'Closed', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: place.isOpen ? AppColors.success : AppColors.textLight))),
        ]),
        Text(place.desc, style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
      ])),
      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text(place.distance, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.green)),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: () { HapticFeedback.lightImpact(); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Calling ${place.phone}...'), backgroundColor: AppColors.green)); },
          child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: AppColors.successLt, borderRadius: BorderRadius.circular(6)), child: const Row(children: [Icon(Icons.phone_rounded, size: 12, color: AppColors.success), SizedBox(width: 3), Text('Call', style: TextStyle(fontSize: 11, color: AppColors.success, fontWeight: FontWeight.w700))])),
        ),
      ]),
    ]),
  );
}
