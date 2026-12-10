import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/auth_gateway.dart';
import '../widgets/ui.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});
  @override
  State<DocumentsScreen> createState() => _DocumentsState();
}

class _DocumentsState extends State<DocumentsScreen> {
  final _api = AuthGateway.instance.api;
  final items = <_Document>[
    _Document('Paspor', 'Pastikan masa berlaku masih mencukupi', Icons.book_outlined),
    _Document('Visa Umrah', 'Dokumen visa perjalanan', Icons.assignment_ind_outlined),
    _Document('Tiket pesawat', 'Tiket pergi dan pulang', Icons.flight_outlined),
    _Document('Bukti akomodasi', 'Informasi hotel selama perjalanan', Icons.hotel_outlined),
    _Document('Identitas pribadi', 'Salinan identitas dan kontak darurat', Icons.badge_outlined),
  ];
  bool loading = true;
  String? error;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { loading = true; error = null; });
    try {
      final result = await _api.get('/api/documents');
      final rows = result is List ? result : (result is Map ? result['data'] as List? ?? [] : []);
      final saved = rows.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      if (!mounted) return;
      setState(() {
        for (final item in items) {
          Map<String, dynamic>? match;
          for (final document in saved) {
            if (document['title'] == item.title) { match = document; break; }
          }
          item.id = match?['id']?.toString();
          item.ready = match != null;
        }
        loading = false;
      });
    } catch (e) { if (mounted) setState(() { error = e.toString(); loading = false; }); }
  }

  Future<void> _toggle(_Document item, bool ready) async {
    try {
      if (ready) {
        final result = await _api.post('/api/documents', data: {'title': item.title, 'mime_type': 'checklist/status'});
        final map = Map<String, dynamic>.from(result as Map);
        setState(() { item.id = '${map['id']}'; item.ready = true; });
      } else if (item.id != null) {
        await _api.delete('/api/documents/${item.id}');
        setState(() { item.id = null; item.ready = false; });
      }
    } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()))); }
  }

  @override
  Widget build(BuildContext context) {
    final done = items.where((e) => e.ready).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Dokumen perjalanan'), actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh_rounded))]),
      body: RefreshIndicator(onRefresh: _load, child: ListView(padding: const EdgeInsets.fromLTRB(22, 8, 22, 30), children: [
        const PageIntro(kicker: 'Checklist dokumen', title: 'Berkas siap, hati tenang', subtitle: 'Pantau dokumen penting agar tidak ada yang terlewat sebelum keberangkatan.'),
        AppCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Expanded(child: Text('Kesiapan dokumen', style: TextStyle(fontWeight: FontWeight.w800))),
            Text('$done/${items.length} siap', style: const TextStyle(color: C.sage, fontWeight: FontWeight.w900)),
          ]),
          const SizedBox(height: 10),
          ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: done / items.length, minHeight: 8, color: C.sage, backgroundColor: C.soft)),
        ])),
        const SizedBox(height: 18),
        if (loading) const Center(child: CircularProgressIndicator()),
        if (error != null) Text('Gagal memuat dokumen: $error', style: const TextStyle(color: C.coral, fontSize: 11)),
        for (final item in items) ...[
          AppCard(Row(children: [
            Container(width: 43, height: 43, decoration: BoxDecoration(color: C.soft, borderRadius: BorderRadius.circular(13)), child: Icon(item.icon, color: C.green)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
              const SizedBox(height: 3),
              Text(item.description, style: const TextStyle(color: C.muted, fontSize: 10)),
            ])),
            Checkbox(value: item.ready, activeColor: C.sage, onChanged: loading ? null : (v) => _toggle(item, v ?? false)),
          ])),
          const SizedBox(height: 9),
        ],
        const SizedBox(height: 8),
        const Text('Status checklist disimpan di database. File fisik belum diunggah; fitur unggah memerlukan endpoint dan penyimpanan file.', style: TextStyle(color: C.muted, fontSize: 10, height: 1.5)),
      ])),
    );
  }
}

class _Document {
  _Document(this.title, this.description, this.icon);
  final String title, description;
  final IconData icon;
  String? id;
  bool ready = false;
}
