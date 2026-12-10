import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import '../services/auth_gateway.dart';

class ManasikScreen extends StatefulWidget {
  const ManasikScreen({super.key});
  @override
  State<ManasikScreen> createState() => _ManasikState();
}

class _ManasikState extends State<ManasikScreen> {
  final completed = <int>{};
  bool loading = true;
  String? error;

  @override
  void initState() { super.initState(); _loadProgress(); }

  Future<void> _loadProgress() async {
    try {
      final result = await AuthGateway.instance.api.get('/api/manasik-progress');
      final rows = result is List ? result : (result is Map ? result['data'] as List? ?? [] : []);
      if (!mounted) return;
      setState(() {
        completed
          ..clear()
          ..addAll(rows.where((e) => e is Map && (e['completed'] == true || e['completed'] == 1))
            .map((e) => ['ihram','tawaf','sai','tahallul'].indexOf('${e['lesson_key']}'))
            .where((i) => i >= 0));
        loading = false;
      });
    } catch (e) { if (mounted) setState(() { error = e.toString(); loading = false; }); }
  }

  Future<void> _setCompleted(int index, bool value) async {
    setState(() => value ? completed.add(index) : completed.remove(index));
    try {
      await AuthGateway.instance.api.post('/api/manasik-progress', data: {
        'lesson_key': ['ihram','tawaf','sai','tahallul'][index],
        'completed': value,
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => value ? completed.remove(index) : completed.add(index));
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }
  final steps = const [
    _StepData('Ihram dan niat', 'Memulai ihram dari miqat dengan niat Umrah dan memperhatikan larangan ihram.', Icons.checkroom_rounded, 'Sebelum memasuki Makkah'),
    _StepData('Tawaf', 'Mengelilingi Ka’bah sebanyak tujuh putaran, dimulai sejajar Hajar Aswad.', Icons.sync_rounded, 'Masjidil Haram'),
    _StepData('Sa’i', 'Berjalan antara Bukit Safa dan Marwah sebanyak tujuh kali perjalanan.', Icons.directions_walk_rounded, 'Safa – Marwah'),
    _StepData('Tahallul', 'Memotong atau mencukur rambut sebagai penanda selesainya rangkaian Umrah.', Icons.content_cut_rounded, 'Setelah Sa’i'),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Panduan manasik')),
    body: ListView(padding: const EdgeInsets.fromLTRB(22, 8, 22, 30), children: [
      const PageIntro(kicker: 'Bekal ibadah', title: 'Kenali tahapan Umrah', subtitle: 'Ringkasan tahapan utama sebagai pengingat belajar. Ikuti arahan pembimbing dan tuntunan yang kamu yakini.'),
      if (loading) const Center(child: CircularProgressIndicator()),
      if (error != null) Text('Gagal memuat progres: $error', style: const TextStyle(color: C.coral, fontSize: 11)),
      AppCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Expanded(child: Text('Progres belajar', style: TextStyle(fontWeight: FontWeight.w800))),
          Text('${completed.length}/${steps.length}', style: const TextStyle(color: C.sage, fontWeight: FontWeight.w900)),
        ]),
        const SizedBox(height: 10),
        ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: completed.length / steps.length, minHeight: 8, color: C.sage, backgroundColor: C.soft)),
      ])),
      const SizedBox(height: 20),
      for (var i = 0; i < steps.length; i++) ...[
        AppCard(Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 46, height: 46, decoration: BoxDecoration(color: C.soft, borderRadius: BorderRadius.circular(14)), child: Icon(steps[i].icon, color: C.green)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('TAHAP ${i + 1}', style: const TextStyle(color: C.sage, fontSize: 9, letterSpacing: 1.3, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text(steps[i].title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            const SizedBox(height: 5),
            Text(steps[i].description, style: const TextStyle(color: C.muted, fontSize: 10, height: 1.5)),
            const SizedBox(height: 6),
            Text(steps[i].location, style: const TextStyle(color: C.warning, fontSize: 10, fontWeight: FontWeight.w700)),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              value: completed.contains(i),
              onChanged: (v) => _setCompleted(i, v == true),
              title: const Text('Tandai sudah dipelajari', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
              controlAffinity: ListTileControlAffinity.leading,
            ),
          ])),
        ])),
        const SizedBox(height: 10),
      ],
      const AppCard(Text('Catatan: halaman ini merupakan ringkasan edukasi, bukan pengganti bimbingan manasik dari pembimbing atau otoritas keagamaan.', style: TextStyle(color: C.muted, fontSize: 10, height: 1.5))),
    ]),
  );
}

class _StepData {
  const _StepData(this.title, this.description, this.icon, this.location);
  final String title, description, location;
  final IconData icon;
}
