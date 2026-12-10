
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/theme.dart';
import '../services/auth_gateway.dart';
import '../widgets/ui.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreState();
}

class _ExploreState extends State<ExploreScreen> {
  int tab = 0;
  String query = '';
  String city = 'Semua kota';
  String sort = 'Direkomendasikan';
  bool loading = true;
  String? error;

  List<Map<String, dynamic>> transports = [];
  List<Map<String, dynamic>> hotels = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  List<Map<String, dynamic>> _asRows(dynamic value) {
    final rows = value is List
        ? value
        : value is Map
            ? value['data']
            : null;

    if (rows is! List) return [];

    return rows
        .whereType<Map>()
        .map((row) => Map<String, dynamic>.from(row))
        .toList();
  }

  Future<void> _load() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      error = null;
    });

    try {
      final results = await Future.wait([
        AuthGateway.instance.api.get('/api/explore/trains'),
        AuthGateway.instance.api.get('/api/explore/hotels'),
      ]);

      if (!mounted) return;

      setState(() {
        transports = _asRows(results[0]);
        hotels = _asRows(results[1]);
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

  List<Map<String, dynamic>> get _visibleItems {
    final source = tab == 0 ? transports : hotels;
    final needle = query.trim().toLowerCase();

    var result = source.where((item) {
      final itemCity = '${item['city'] ?? ''}'.toLowerCase();
      final origin =
          '${item['originCity'] ?? item['origin_city'] ?? ''}'.toLowerCase();
      final destination =
          '${item['destinationCity'] ?? item['destination_city'] ?? ''}'
              .toLowerCase();

      final cityMatch = city == 'Semua kota' ||
          (tab == 1
              ? itemCity == city.toLowerCase()
              : origin == city.toLowerCase() ||
                  destination == city.toLowerCase());

      final searchable = [
        item['name'],
        item['operatorName'],
        item['operator_name'],
        item['routeLabel'],
        item['route_label'],
        item['originCity'],
        item['origin_city'],
        item['destinationCity'],
        item['destination_city'],
        item['city'],
        item['area'],
        item['address'],
        item['facilities'],
        item['description'],
      ].whereType<Object>().join(' ').toLowerCase();

      return cityMatch && (needle.isEmpty || searchable.contains(needle));
    }).toList();

    if (tab == 1 && sort == 'Harga terendah') {
      result.sort(
        (a, b) => _number(
          a['pricePerNightSar'] ?? a['price_per_night_sar'],
        ).compareTo(
          _number(b['pricePerNightSar'] ?? b['price_per_night_sar']),
        ),
      );
    } else if (tab == 1 && sort == 'Rating tertinggi') {
      result.sort(
        (a, b) => _number(b['rating']).compareTo(_number(a['rating'])),
      );
    } else {
      result.sort(
        (a, b) => '${a['name'] ?? ''}'.compareTo('${b['name'] ?? ''}'),
      );
    }

    return result;
  }

  double _number(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse('$value') ?? 0;
  }

  String _money(dynamic value) {
    final amount = _number(value);

    if (amount <= 0) return 'Cek harga terbaru';

    return 'SAR ${amount.toStringAsFixed(0)}';
  }

  Future<void> _openUrl(String? value) async {
    if (value == null || value.trim().isEmpty) {
      _showLinkError('Tautan pemesanan belum tersedia.');
      return;
    }

    final rawUrl = value.trim();
    final uri = Uri.tryParse(rawUrl);

    if (uri == null ||
        !uri.hasAuthority ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      _showLinkError('Alamat tautan tidak valid.');
      return;
    }

    try {
      final opened = await launchUrl(
        uri,
        mode: LaunchMode.platformDefault,
      );

      if (!opened && mounted) {
        _showLinkError('Browser tidak dapat membuka tautan tersebut.');
      }
    } catch (e) {
      if (mounted) {
        _showLinkError('Gagal membuka tautan: $e');
      }
    }
  }

  void _showLinkError(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _showDetail(Map<String, dynamic> item) {
    final isHotel = tab == 1;

    final name = '${item['name'] ?? 'Informasi perjalanan'}';

    final subtitle = isHotel
        ? '${item['area'] ?? item['city'] ?? 'Arab Saudi'} · ${item['city'] ?? ''}'
        : '${item['routeLabel'] ?? item['route_label'] ?? '${item['originCity'] ?? item['origin_city'] ?? ''} → ${item['destinationCity'] ?? item['destination_city'] ?? ''}'}';

    final description =
        '${item['description'] ?? 'Informasi belum tersedia.'}';

    final bookingUrl =
        '${item['bookingUrl'] ?? item['booking_url'] ?? ''}';

    final mapUrl = '${item['mapUrl'] ?? item['map_url'] ?? ''}';

    final price = isHotel
        ? _money(
            item['pricePerNightSar'] ?? item['price_per_night_sar'],
          )
        : _money(item['priceSar'] ?? item['price_sar']);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
                const SizedBox(height: 7),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: C.sage,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  description,
                  style: const TextStyle(fontSize: 13, height: 1.5),
                ),
                const SizedBox(height: 16),
                _DetailLine(
                  icon: isHotel
                      ? Icons.payments_outlined
                      : Icons.schedule_rounded,
                  title: isHotel ? 'Harga per malam' : 'Informasi tarif',
                  value: price,
                ),
                if (isHotel && item['rating'] != null)
                  _DetailLine(
                    icon: Icons.star_rounded,
                    title: 'Rating',
                    value: '${item['rating']} / 5',
                  ),
                if (isHotel && item['address'] != null)
                  _DetailLine(
                    icon: Icons.location_on_outlined,
                    title: 'Alamat',
                    value: '${item['address']}',
                  ),
                if (!isHotel &&
                    (item['operatorName'] ?? item['operator_name']) != null)
                  _DetailLine(
                    icon: Icons.business_outlined,
                    title: 'Operator',
                    value:
                        '${item['operatorName'] ?? item['operator_name']}',
                  ),
                if (!isHotel &&
                    (item['durationLabel'] ?? item['duration_label']) != null)
                  _DetailLine(
                    icon: Icons.timelapse_rounded,
                    title: 'Durasi referensi',
                    value:
                        '${item['durationLabel'] ?? item['duration_label']}',
                  ),
                const SizedBox(height: 18),
                if (bookingUrl.isNotEmpty)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _openUrl(bookingUrl),
                      icon: const Icon(Icons.open_in_new_rounded),
                      label: Text(
                        isHotel
                            ? 'Cek harga & pemesanan'
                            : 'Cek jadwal & pemesanan',
                      ),
                    ),
                  ),
                if (mapUrl.isNotEmpty) ...[
                  const SizedBox(height: 9),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _openUrl(mapUrl),
                      icon: const Icon(Icons.map_outlined),
                      label: const Text('Lihat lokasi'),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                const Text(
                  'Harga, jadwal, dan ketersediaan dapat berubah. Periksa kembali pada situs penyedia sebelum melakukan pemesanan.',
                  style: TextStyle(
                    color: C.muted,
                    fontSize: 10,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _visibleItems;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 30),
        children: [
          const PageIntro(
            kicker: 'Temukan informasi',
            title: 'Jelajahi perjalanan',
            subtitle:
                'Cari transportasi dan penginapan untuk perjalanan Umrah mandiri.',
          ),
          TextField(
            onChanged: (value) => setState(() => query = value),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search_rounded),
              hintText: 'Cari nama, rute, kota, atau area',
              suffixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 16),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(
                value: 0,
                label: Text('Transportasi'),
                icon: Icon(Icons.train_rounded),
              ),
              ButtonSegment(
                value: 1,
                label: Text('Akomodasi'),
                icon: Icon(Icons.hotel_rounded),
              ),
            ],
            selected: {tab},
            onSelectionChanged: (value) {
              setState(() {
                tab = value.first;
                city = 'Semua kota';
                sort = 'Direkomendasikan';
              });
            },
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: city,
                  decoration: const InputDecoration(
                    labelText: 'Kota',
                    prefixIcon: Icon(Icons.location_city_rounded),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Semua kota',
                      child: Text('Semua kota'),
                    ),
                    DropdownMenuItem(
                      value: 'Makkah',
                      child: Text('Makkah'),
                    ),
                    DropdownMenuItem(
                      value: 'Madinah',
                      child: Text('Madinah'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() => city = value ?? 'Semua kota');
                  },
                ),
              ),
              if (tab == 1) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: sort,
                    decoration: const InputDecoration(
                      labelText: 'Urutkan',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Direkomendasikan',
                        child: Text('Nama'),
                      ),
                      DropdownMenuItem(
                        value: 'Harga terendah',
                        child: Text('Harga terendah'),
                      ),
                      DropdownMenuItem(
                        value: 'Rating tertinggi',
                        child: Text('Rating tertinggi'),
                      ),
                    ],
                    onChanged: (value) {
                      setState(
                        () => sort = value ?? 'Direkomendasikan',
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 22),
          Heading(
            tab == 0 ? 'Transportasi tersedia' : 'Penginapan tersedia',
          ),
          if (loading)
            const Padding(
              padding: EdgeInsets.all(28),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (!loading && error != null)
            AppCard(
              Column(
                children: [
                  const Icon(
                    Icons.cloud_off_rounded,
                    color: C.coral,
                    size: 30,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Informasi belum dapat dimuat',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: C.muted,
                      fontSize: 10,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _load,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          if (!loading && error == null && items.isEmpty)
            const EmptyHint(
              icon: Icons.travel_explore_rounded,
              title: 'Belum ada hasil',
              description:
                  'Ubah kata kunci atau filter. Data katalog akan muncul setelah database Jelajah diisi.',
            ),
          if (!loading && error == null)
            for (final item in items) ...[
              _ExploreCard(
                item: item,
                isHotel: tab == 1,
                onTap: () => _showDetail(item),
              ),
              const SizedBox(height: 11),
            ],
          const SizedBox(height: 8),
          const AppCard(
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  color: C.sage,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'SHAFARAH membantu mencari dan membandingkan informasi. Pemesanan dan pembayaran dilakukan langsung melalui penyedia layanan. Selalu periksa harga serta jadwal terbaru.',
                    style: TextStyle(
                      color: C.muted,
                      fontSize: 10,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExploreCard extends StatelessWidget {
  const _ExploreCard({
    required this.item,
    required this.isHotel,
    required this.onTap,
  });

  final Map<String, dynamic> item;
  final bool isHotel;
  final VoidCallback onTap;

  double _number(dynamic value) {
    return value is num ? value.toDouble() : double.tryParse('$value') ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final name = '${item['name'] ?? 'Pilihan perjalanan'}';

    final subtitle = isHotel
        ? '${item['area'] ?? item['city'] ?? ''} · ${item['city'] ?? ''}'
        : '${item['routeLabel'] ?? item['route_label'] ?? '${item['originCity'] ?? item['origin_city'] ?? ''} → ${item['destinationCity'] ?? item['destination_city'] ?? ''}'}';

    final price = isHotel
        ? _number(
            item['pricePerNightSar'] ?? item['price_per_night_sar'],
          )
        : _number(item['priceSar'] ?? item['price_sar']);

    final distance = _number(
      item['distanceKm'] ?? item['distance_km'],
    );

    return AppCard(
      Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: C.soft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              isHotel ? Icons.hotel_rounded : Icons.train_rounded,
              color: C.green,
              size: 25,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: C.sage,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  isHotel
                      ? (distance > 0
                          ? '${distance.toStringAsFixed(1)} km dari pusat area · ${price > 0 ? 'SAR ${price.toStringAsFixed(0)}/malam' : 'Cek harga terbaru'}'
                          : (price > 0
                              ? 'SAR ${price.toStringAsFixed(0)}/malam'
                              : 'Harga perlu diperiksa di penyedia'))
                      : '${item['operatorName'] ?? item['operator_name'] ?? 'Penyedia transportasi'} · ${item['durationLabel'] ?? item['duration_label'] ?? 'Lihat detail rute'}',
                  style: const TextStyle(
                    color: C.muted,
                    fontSize: 10,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: C.muted,
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: C.sage),
          const SizedBox(width: 10),
          SizedBox(
            width: 115,
            child: Text(
              title,
              style: const TextStyle(
                color: C.muted,
                fontSize: 11,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
