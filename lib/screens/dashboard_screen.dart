
import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/auth_gateway.dart';
import '../widgets/ui.dart';
import 'itinerary_screen.dart';
import 'manasik_screen.dart';
import 'documents_screen.dart';
import 'crowd_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardState();
}

class _DashboardState extends State<DashboardScreen> {
  String userName = 'Jamaah';
  List<Map<String, dynamic>> agenda = [];
  int documentCount = 0;
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  List<Map<String, dynamic>> _toMapList(dynamic response) {
    dynamic rows = response;

    if (response is Map) {
      rows = response['data'] ?? [];
    }

    if (rows is! List) return [];

    return rows
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Future<void> _load({bool showLoading = true}) async {
    if (!mounted) return;

    if (showLoading) {
      setState(() {
        loading = true;
        error = null;
      });
    }

    try {
      final results = await Future.wait([
        AuthGateway.instance.api.get('/api/auth/me'),
        AuthGateway.instance.api.get('/api/itineraries'),
        AuthGateway.instance.api.get('/api/documents'),
      ]);

      final profileResponse = results[0];

      final profile = profileResponse is Map
          ? profileResponse['user']
          : null;

      final agendaRows = _toMapList(results[1]);
      final documentRows = _toMapList(results[2]);

      agendaRows.sort((a, b) {
        return '${a['start_at'] ?? ''}'
            .compareTo('${b['start_at'] ?? ''}');
      });

      if (!mounted) return;

      setState(() {
        if (profile is Map) {
          userName = '${profile['name'] ?? 'Jamaah'}';
        }

        agenda = agendaRows;
        documentCount = documentRows.length;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  Future<void> _open(BuildContext context, Widget page) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );

    // Perbarui data setelah pengguna kembali dari halaman fitur.
    if (mounted) await _load(showLoading: false);
  }

  String _time(dynamic value) {
    final d = DateTime.tryParse('$value')?.toLocal();

    if (d == null) return '--.--';

    return '${d.hour.toString().padLeft(2, '0')}.'
        '${d.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 560 ? 4 : 2;
    final progress =
        (documentCount / 5).clamp(0.0, 1.0).toDouble();

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 30),
      children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ASSALAMU’ALAIKUM, ${userName.toUpperCase()}',
                      style: const TextStyle(
                        color: C.sage,
                        fontSize: 9,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Apa kabar hari ini?',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Persiapkan perjalanan ibadah dengan tenang.',
                      style: TextStyle(color: C.muted, fontSize: 11),
                    ),
                  ],
                ),
              ),

            ],
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF12382F),
                  Color(0xFF28604E),
                  Color(0xFF477A63),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: C.green.withValues(alpha: .16),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Stack(
              children: [
                const Positioned(
                  right: -8,
                  top: 0,
                  child: Icon(
                    Icons.mosque_rounded,
                    size: 105,
                    color: Color(0x20FFFFFF),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'PERJALANAN SAYA',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 9,
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .14),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: const Text(
                            '●  Dalam persiapan',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Perjalanan Umrah',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Makkah · Madinah · Arab Saudi',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_month_rounded,
                          color: C.sand,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            agenda.isNotEmpty
                                ? '${_time(agenda.first['start_at'])} · Agenda terdekat'
                                : 'Tanggal keberangkatan belum diatur',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              _open(context, const ItineraryScreen()),
                          style: TextButton.styleFrom(
                            foregroundColor: C.sand,
                          ),
                          child: const Text(
                            'Atur',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Heading('Progres persiapan'),
          AppCard(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Checklist dokumen',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    Text(
                      '$documentCount dari 5',
                      style: const TextStyle(
                        color: C.sage,
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 9,
                    backgroundColor: C.soft,
                    color: C.sage,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Progres dihitung dari checklist dokumen yang tersimpan.',
                  style: TextStyle(color: C.muted, fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Heading('Akses cepat'),
          GridView.count(
            crossAxisCount: columns,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: width < 380 ? 1.02 : 1.18,
            children: [
              FeatureTile(
                icon: Icons.route_rounded,
                title: 'Itinerary',
                subtitle: 'Atur agenda perjalanan',
                color: C.sage,
                onTap: () => _open(context, const ItineraryScreen()),
              ),
              FeatureTile(
                icon: Icons.menu_book_rounded,
                title: 'Panduan Manasik',
                subtitle: 'Pelajari tahapan Umrah',
                color: C.warning,
                onTap: () => _open(context, const ManasikScreen()),
              ),
              FeatureTile(
                icon: Icons.folder_copy_rounded,
                title: 'Dokumen',
                subtitle: 'Cek kesiapan berkas',
                color: C.blue,
                onTap: () => _open(context, const DocumentsScreen()),
              ),
              FeatureTile(
                icon: Icons.groups_2_rounded,
                title: 'Kepadatan',
                subtitle: 'Lihat laporan jamaah',
                color: C.coral,
                onTap: () => _open(context, const CrowdScreen()),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Heading(
            'Agenda berikutnya',
            action: 'Lihat semua',
            onAction: () => _open(context, const ItineraryScreen()),
          ),
          if (loading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(),
              ),
            ),
          if (error != null)
            Text(
              'Gagal memuat dashboard: $error',
              style: const TextStyle(
                color: C.coral,
                fontSize: 11,
              ),
            ),
          if (!loading && agenda.isEmpty)
            const EmptyHint(
              icon: Icons.event_note_rounded,
              title: 'Belum ada agenda',
              description:
                  'Agenda yang kamu tambahkan akan muncul di sini.',
            ),
          if (!loading && agenda.isNotEmpty)
            AppCard(
              Column(
                children: [
                  for (var i = 0; i < agenda.take(3).length; i++) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 52,
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          decoration: BoxDecoration(
                            color: C.soft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _time(agenda[i]['start_at']),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: C.green,
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${agenda[i]['title'] ?? 'Agenda'}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${agenda[i]['location'] ?? 'Lokasi belum diatur'}',
                                style: const TextStyle(
                                  color: C.muted,
                                  fontSize: 10,
                                ),
                              ),
                              const SizedBox(height: 5),
                              StatusBadge(
                                '${agenda[i]['status'] ?? 'planned'}',
                                good: true,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (i != agenda.take(3).length - 1)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 13),
                        child: Divider(height: 1),
                      ),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 18),
          const AppCard(
            Row(
              children: [
                Icon(Icons.lightbulb_outline_rounded, color: C.warning),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Pastikan masa berlaku paspor dan dokumen perjalanan sudah diperiksa.',
                    style: TextStyle(
                      color: C.muted,
                      fontSize: 10,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
