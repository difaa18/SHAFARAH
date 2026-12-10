import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/auth_gateway.dart';
import '../widgets/ui.dart';

class ItineraryScreen extends StatefulWidget {
  const ItineraryScreen({super.key});
  @override
  State<ItineraryScreen> createState() => _ItineraryState();
}

class _ItineraryState extends State<ItineraryScreen> {
  final _api = AuthGateway.instance.api;
  List<Map<String, dynamic>> agenda = [];
  bool loading = true;
  String? error;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { loading = true; error = null; });
    try {
      final result = await _api.get('/api/itineraries');
      final rows = result is List ? result : (result is Map ? result['data'] as List? ?? [] : []);
      if (!mounted) return;
      setState(() { agenda = rows.map((e) => Map<String, dynamic>.from(e as Map)).toList(); loading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { error = e.toString(); loading = false; });
    }
  }

  String _date(dynamic value) {
    final d = DateTime.tryParse('$value')?.toLocal();
    if (d == null) return 'Tanggal belum diatur';
    final h = d.hour.toString().padLeft(2, '0');
    final m = d.minute.toString().padLeft(2, '0');
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year} · $h.$m';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Itinerary perjalanan'), actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh_rounded))]),
    floatingActionButton: FloatingActionButton.extended(onPressed: loading ? null : _addAgenda, backgroundColor: C.green, foregroundColor: Colors.white, icon: const Icon(Icons.add_rounded), label: const Text('Tambah agenda')),
    body: RefreshIndicator(onRefresh: _load, child: ListView(padding: const EdgeInsets.fromLTRB(22, 8, 22, 100), children: [
      const PageIntro(kicker: 'Rencana perjalanan', title: 'Susun langkahmu', subtitle: 'Atur jadwal perjalanan agar setiap perpindahan lebih mudah dipantau.'),
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: C.soft, borderRadius: BorderRadius.circular(18)), child: const Row(children: [
        Icon(Icons.calendar_month_rounded, color: C.green), SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Tanggal keberangkatan', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
          Text('Atur tanggal pada agenda perjalananmu', style: TextStyle(color: C.muted, fontSize: 10)),
        ])),
      ])),
      const SizedBox(height: 20),
      const Heading('Agenda perjalanan'),
      if (loading) const Padding(padding: EdgeInsets.all(30), child: Center(child: CircularProgressIndicator())),
      if (!loading && error != null) AppCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Gagal memuat agenda', style: TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 5), Text(error!, style: const TextStyle(color: C.muted, fontSize: 11)),
        TextButton.icon(onPressed: _load, icon: const Icon(Icons.refresh), label: const Text('Coba lagi')),
      ])),
      if (!loading && error == null && agenda.isEmpty) const EmptyHint(icon: Icons.event_note_rounded, title: 'Belum ada agenda', description: 'Tambahkan jadwal pertama perjalananmu.'),
      if (!loading) for (final item in agenda) ...[
        AppCard(Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.event_available_rounded, color: C.green),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${item['title'] ?? 'Agenda'}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            const SizedBox(height: 4),
            Text('${item['location'] ?? 'Lokasi belum diatur'}', style: const TextStyle(color: C.muted, fontSize: 10)),
            const SizedBox(height: 5),
            Text(_date(item['start_at']), style: const TextStyle(color: C.sage, fontSize: 10, fontWeight: FontWeight.w700)),
            const SizedBox(height: 5),
            StatusBadge('${item['status'] ?? 'planned'}', good: true),
          ])),
          IconButton(onPressed: () => _delete('${item['id']}'), icon: const Icon(Icons.delete_outline_rounded, color: C.coral, size: 19)),
        ])),
        const SizedBox(height: 9),
      ],
      const SizedBox(height: 10),
      const Text('Agenda disimpan ke akunmu melalui server SHAFARAH.', style: TextStyle(color: C.muted, fontSize: 10)),
    ])),
  );

  Future<void> _addAgenda() async {
    final title = TextEditingController();
    final place = TextEditingController();
    final description = TextEditingController();
    DateTime selected = DateTime.now();
    final ok = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setDialog) => AlertDialog(
      title: const Text('Tambah agenda'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: title, decoration: const InputDecoration(labelText: 'Nama kegiatan')),
        const SizedBox(height: 10),
        TextField(controller: place, decoration: const InputDecoration(labelText: 'Lokasi')),
        const SizedBox(height: 10),
        TextField(controller: description, decoration: const InputDecoration(labelText: 'Keterangan (opsional)')),
        const SizedBox(height: 10),
        OutlinedButton.icon(onPressed: () async {
          final picked = await showDatePicker(context: ctx, initialDate: selected, firstDate: DateTime(2020), lastDate: DateTime(2100));
          if (picked != null) setDialog(() => selected = DateTime(picked.year, picked.month, picked.day, selected.hour, selected.minute));
        }, icon: const Icon(Icons.calendar_month), label: Text('Tanggal: ${selected.day}/${selected.month}/${selected.year}')),
        OutlinedButton.icon(onPressed: () async {
          final picked = await showTimePicker(context: ctx, initialTime: TimeOfDay.fromDateTime(selected));
          if (picked != null) setDialog(() => selected = DateTime(selected.year, selected.month, selected.day, picked.hour, picked.minute));
        }, icon: const Icon(Icons.schedule), label: Text('Waktu: ${selected.hour.toString().padLeft(2,'0')}.${selected.minute.toString().padLeft(2,'0')}')),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Simpan')),
      ],
    )));
    if (ok == true && title.text.trim().isNotEmpty && mounted) {
      try {
        await _api.post('/api/itineraries', data: {'title': title.text.trim(), 'location': place.text.trim(), 'description': description.text.trim(), 'start_at': selected.toIso8601String(), 'status': 'planned'});
        await _load();
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
    title.dispose(); place.dispose(); description.dispose();
  }

  Future<void> _delete(String id) async {
    try { await _api.delete('/api/itineraries/$id'); await _load(); }
    catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()))); }
  }
}
