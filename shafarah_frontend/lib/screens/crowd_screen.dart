import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/auth_gateway.dart';
import '../widgets/ui.dart';

class CrowdScreen extends StatefulWidget {
  const CrowdScreen({super.key});
  @override
  State<CrowdScreen> createState() => _CrowdState();
}

class _CrowdState extends State<CrowdScreen> {
  final reports = <_CrowdReport>[];
  bool loading = true;
  String? error;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { loading = true; error = null; });
    try {
      final result = await AuthGateway.instance.api.get('/api/crowd-reports');
      final rows = result is List ? result : (result is Map ? result['data'] as List? ?? [] : []);
      if (!mounted) return;
      setState(() {
        reports
          ..clear()
          ..addAll(rows.map((e) {
            final m = Map<String, dynamic>.from(e as Map);
            final level = '${m['crowd_level'] ?? 'medium'}';
            return _CrowdReport('${m['area']}', level == 'low' ? 'Relatif lengang' : level == 'high' ? 'Ramai' : 'Sedang', '${m['notes'] ?? 'Tanpa catatan'}', _time(m['created_at']), level == 'low' ? C.success : level == 'high' ? C.coral : C.warning);
          }));
        loading = false;
      });
    } catch (e) { if (mounted) setState(() { error = e.toString(); loading = false; }); }
  }

  String _time(dynamic raw) {
    final d = DateTime.tryParse('$raw')?.toLocal();
    if (d == null) return 'Waktu tidak tersedia';
    final diff = DateTime.now().difference(d).inMinutes;
    return diff < 1 ? 'Baru saja' : '$diff menit lalu';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Info kepadatan'), actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh_rounded))]),
    floatingActionButton: FloatingActionButton.extended(onPressed: _report, backgroundColor: C.green, foregroundColor: Colors.white, icon: const Icon(Icons.add_location_alt_outlined), label: const Text('Buat laporan')),
    body: RefreshIndicator(onRefresh: _load, child: ListView(padding: const EdgeInsets.fromLTRB(22, 8, 22, 100), children: [
      const PageIntro(kicker: 'Pantau kondisi', title: 'Info area ibadah', subtitle: 'Laporan kondisi area yang dikirim oleh pengguna SHAFARAH.'),
      Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(color: const Color(0xFFF5EBDD), borderRadius: BorderRadius.circular(17)), child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.info_outline_rounded, color: C.warning), SizedBox(width: 10),
        Expanded(child: Text('Laporan bersifat kontribusi pengguna, bukan data sensor atau informasi resmi. Selalu ikuti petunjuk petugas setempat.', style: TextStyle(color: C.green, fontSize: 10, height: 1.5))),
      ])),
      const SizedBox(height: 20),
      const Heading('Laporan terbaru'),
      if (loading) const Center(child: CircularProgressIndicator()),
      if (error != null) Text('Gagal memuat laporan: $error', style: const TextStyle(color: C.coral, fontSize: 11)),
      if (!loading && reports.isEmpty) const EmptyHint(icon: Icons.groups_outlined, title: 'Belum ada laporan', description: 'Jadilah pengguna pertama yang membagikan kondisi area.'),
      for (final report in reports) ...[
        AppCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(report.area, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13))),
            StatusBadge(report.level, good: report.color == C.success, warning: report.color != C.success),
          ]),
          const SizedBox(height: 8),
          Text(report.description, style: const TextStyle(color: C.muted, fontSize: 11, height: 1.5)),
          const SizedBox(height: 9),
          Row(children: [const Icon(Icons.access_time_rounded, size: 13, color: C.muted), const SizedBox(width: 5), Text(report.time, style: const TextStyle(color: C.muted, fontSize: 9))]),
        ])),
        const SizedBox(height: 10),
      ],
    ])),
  );

  void _report() {
    String area = 'Area Mataf';
    String level = 'Sedang';
    final note = TextEditingController();
    showDialog<void>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setDialog) => AlertDialog(
      title: const Text('Laporan kondisi area'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        DropdownButtonFormField<String>(initialValue: area, decoration: const InputDecoration(labelText: 'Lokasi'), items: const ['Area Mataf', 'Area Sa’i', 'Pintu masuk', 'Area sekitar'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) => setDialog(() => area = v ?? area)),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(initialValue: level, decoration: const InputDecoration(labelText: 'Kondisi'), items: const ['Relatif lengang', 'Sedang', 'Ramai'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) => setDialog(() => level = v ?? level)),
        const SizedBox(height: 10),
        TextField(controller: note, maxLines: 2, decoration: const InputDecoration(labelText: 'Catatan (opsional)')),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
        FilledButton(onPressed: () async {
          Navigator.pop(ctx);
          final crowdLevel = level == 'Relatif lengang' ? 'low' : level == 'Ramai' ? 'high' : 'medium';
          try {
            await AuthGateway.instance.api.post('/api/crowd-reports', data: {'area': area, 'crowd_level': crowdLevel, 'notes': note.text.trim()});
            await _load();
          } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()))); }
        }, child: const Text('Kirim')),
      ],
    )));
  }
}

class _CrowdReport {
  const _CrowdReport(this.area, this.level, this.description, this.time, this.color);
  final String area, level, description, time;
  final Color color;
}
