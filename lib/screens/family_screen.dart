import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:socket_io_client/socket_io_client.dart' as socket_io;
import '../core/theme.dart';
import '../services/auth_gateway.dart';
import '../widgets/ui.dart';

class FamilyScreen extends StatefulWidget {
  const FamilyScreen({super.key});
  @override
  State<FamilyScreen> createState() => _FamilyState();
}

class _FamilyState extends State<FamilyScreen> {
  final api = AuthGateway.instance.api;
  final List<Map<String, dynamic>> trips = [];
  final List<Map<String, dynamic>> members = [];
  final List<Map<String, dynamic>> invitations = [];
  bool loading = true, sharing = false, busy = false;
  String? error;
  int? tripId;
  String tripName = '';
  Position? position;
  StreamSubscription<Position>? positionSub;
  socket_io.Socket? socket;
  static const socketUrl = String.fromEnvironment('SOCKET_URL', defaultValue: 'http://localhost:3000');

  @override
  void initState() { super.initState(); _load(); }

  @override
  void dispose() {
    positionSub?.cancel();
    if (tripId != null) socket?.emit('family:leave', {'tripId': tripId});
    socket?.disconnect(); socket?.dispose();
    super.dispose();
  }

  Map<String, dynamic> _map(dynamic value) => Map<String, dynamic>.from(value as Map);
  List<Map<String, dynamic>> _rows(dynamic value) {
    if (value is List) return value.map(_map).toList();
    if (value is Map && value['data'] is List) return (value['data'] as List).map(_map).toList();
    return [];
  }

  Future<void> _load() async {
    if (mounted) setState(() { loading = true; error = null; });
    try {
      final results = await Future.wait([
        api.get('/api/family/trips'),
        api.get('/api/family/invitations'),
      ]);
      final loadedTrips = _rows(results[0]);
      final loadedInvites = _rows(results[1]);
      int? selected = tripId;
      if (selected == null || !loadedTrips.any((e) => '${e['id']}' == '$selected')) {
        selected = loadedTrips.isEmpty ? null : int.tryParse('${loadedTrips.first['id']}');
      }
      if (!mounted) return;
      setState(() { trips..clear()..addAll(loadedTrips); invitations..clear()..addAll(loadedInvites); tripId = selected; loading = false; });
      if (selected != null) await _loadMembers(); else { if (mounted) { setState(() => members.clear()); } }
    } catch (e) { if (mounted) setState(() { error = e.toString(); loading = false; }); }
  }

  Future<void> _loadMembers() async {
    final id = tripId; if (id == null) return;
    try {
      final result = await api.get('/api/family/trips/$id/members');
      if (!mounted) return;
      setState(() { members..clear()..addAll(_rows(result)); });
      await _connectSocket(id);
    } catch (e) { if (mounted) setState(() => error = e.toString()); }
  }

  Future<void> _connectSocket(int id) async {
    final token = await AuthGateway.instance.tokenStore.access();
    if (token == null || token.isEmpty) return;
    socket?.disconnect(); socket?.dispose();
    socket = socket_io.io(socketUrl, socket_io.OptionBuilder().setTransports(['websocket']).disableAutoConnect().setAuth({'token': token}).build());
    socket!.onConnect((_) { socket!.emitWithAck('family:join', {'tripId': id}, ack: (ack) { if (ack is Map && ack['ok'] != true && mounted) _message('${ack['message']}'); }); });
    socket!.on('family:location:updated', (data) {
      if (data is Map && mounted) {
        final userId = '${data['userId']}';
        setState(() {
          final index = members.indexWhere((m) => '${m['userId']}' == userId);
          if (index >= 0) { members[index]['latitude'] = data['latitude']; members[index]['longitude'] = data['longitude']; members[index]['lastSeenAt'] = data['updatedAt']; members[index]['isSharing'] = 1; }
        });
      }
    });
    socket!.connect();
  }

  Future<void> _createTrip() async {
    final controller = TextEditingController(text: 'Perjalanan Umrah');
    final name = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Buat lingkar perjalanan'),
      content: TextField(controller: controller, autofocus: true, decoration: const InputDecoration(labelText: 'Nama perjalanan')),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')), FilledButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Buat'))],
    ));
    controller.dispose();
    if (name == null || name.length < 2) return;
    try {
      setState(() => busy = true);
      final result = await api.post('/api/family/trips', data: {'name': name});
      final data = result is Map && result['data'] is Map ? _map(result['data']) : <String, dynamic>{};
      if (mounted) setState(() { tripId = int.tryParse('${data['id']}'); tripName = name; });
      await _load();
    } catch (e) { _message(e.toString()); } finally { if (mounted) setState(() => busy = false); }
  }

  Future<void> _invite() async {
    final id = tripId; if (id == null) { _message('Buat atau pilih perjalanan terlebih dahulu.'); return; }
    final controller = TextEditingController();
    final email = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Undang anggota'),
      content: TextField(controller: controller, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email akun SAFARAH')),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')), FilledButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Kirim undangan'))],
    ));
    controller.dispose(); if (email == null || email.isEmpty) return;
    try {
      final result = await api.post('/api/family/trips/$id/invitations', data: {'email': email});
      final data = result is Map && result['data'] is Map ? _map(result['data']) : <String, dynamic>{};
      _message('Undangan dibuat. Kode: ${data['inviteCode'] ?? '-'}');
      await _load();
    } catch (e) { _message(e.toString()); }
  }

  Future<void> _acceptInvitation(Map<String, dynamic> invite) async {
    try { await api.post('/api/family/invitations/${invite['inviteCode']}/accept', data: {}); await _load(); _message('Berhasil bergabung ke perjalanan.'); }
    catch (e) { _message(e.toString()); }
  }

  Future<Position> _currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) throw Exception('Aktifkan layanan lokasi/GPS perangkat.');
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) throw Exception('Izin lokasi belum diberikan.');
    return Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high));
  }

  Map<String, dynamic> _coords(Position p) => {'tripId': tripId, 'latitude': p.latitude, 'longitude': p.longitude, 'accuracy': p.accuracy};

  Future<void> _toggleSharing(bool value) async {
    final id = tripId; if (id == null) { _message('Buat atau pilih perjalanan terlebih dahulu.'); return; }
    try {
      if (value) {
        final p = await _currentPosition();
        await api.post('/api/family/location/start', data: _coords(p));
        position = p;
        await _connectSocket(id);
        socket?.emit('family:location:update', _coords(p));
        await positionSub?.cancel();
        positionSub = Geolocator.getPositionStream(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 10)).listen((p) async {
          position = p;
          try { await api.put('/api/family/location', data: _coords(p)); socket?.emit('family:location:update', _coords(p)); if (mounted) setState(() {}); } catch (_) {}
        });
      } else {
        await positionSub?.cancel(); positionSub = null;
        await api.post('/api/family/location/stop', data: {'tripId': id});
        position = null;
      }
      if (mounted) setState(() => sharing = value);
      await _loadMembers();
    } catch (e) { _message(e.toString()); if (mounted) setState(() => sharing = false); }
  }

  LatLng get _mapCenter {
    if (position != null) {
      return LatLng(position!.latitude, position!.longitude);
    }
    for (final member in members) {
      final lat = double.tryParse('${member['latitude'] ?? ''}');
      final lng = double.tryParse('${member['longitude'] ?? ''}');
      if (lat != null && lng != null) return LatLng(lat, lng);
    }
    // Default awal ke Masjidil Haram jika belum ada koordinat anggota.
    return const LatLng(21.4225, 39.8262);
  }

  List<Marker> get _mapMarkers {
    final result = <Marker>[];
    for (final member in members) {
      final lat = double.tryParse('${member['latitude'] ?? ''}');
      final lng = double.tryParse('${member['longitude'] ?? ''}');
      if (lat == null || lng == null) continue;
      final name = '${member['name'] ?? 'Anggota'}';
      final active = member['isSharing'] == 1 ||
          member['isSharing'] == true ||
          member['isSharing'] == '1';
      result.add(
        Marker(
          point: LatLng(lat, lng),
          width: 118,
          height: 62,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 5),
                  ],
                ),
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Icon(
                Icons.location_on,
                color: active ? C.green : C.muted,
                size: 30,
              ),
            ],
          ),
        ),
      );
    }
    if (position != null) {
      final alreadyShown = members.any((member) {
        final lat = double.tryParse('${member['latitude'] ?? ''}');
        final lng = double.tryParse('${member['longitude'] ?? ''}');
        return lat != null &&
            lng != null &&
            (lat - position!.latitude).abs() < 0.00001 &&
            (lng - position!.longitude).abs() < 0.00001;
      });
      if (!alreadyShown) {
        result.add(
          Marker(
            point: LatLng(position!.latitude, position!.longitude),
            width: 90,
            height: 58,
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Saya',
                  style: TextStyle(
                    color: C.green,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Icon(Icons.my_location, color: C.green, size: 28),
              ],
            ),
          ),
        );
      }
    }
    return result;
  }

  void _message(String message) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message))); }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.fromLTRB(22, 24, 22, 30), children: [
    const PageIntro(kicker: 'Tetap terhubung', title: 'Lingkar perjalanan', subtitle: 'Buat rombongan, undang keluarga, dan bagikan lokasi selama perjalanan Umrah.'),
    Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(borderRadius: BorderRadius.circular(23), gradient: const LinearGradient(colors: [Color(0xFF163D33), Color(0xFF39705B)])), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [const Expanded(child: Text('Berbagi lokasi GPS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),), Switch(value: sharing, activeThumbColor: C.sand, onChanged: busy ? null : _toggleSharing)]),
      Text(sharing ? 'Lokasi aktif · diperbarui otomatis' : 'Lokasi nonaktif · privasi terlindungi', style: const TextStyle(color: Colors.white70, fontSize: 10)),
      if (position != null) ...[const SizedBox(height: 8), Text('Lat ${position!.latitude.toStringAsFixed(6)} · Lng ${position!.longitude.toStringAsFixed(6)}', style: const TextStyle(color: Colors.white, fontSize: 10))],
      const SizedBox(height: 12),
      ClipRRect(
        borderRadius: BorderRadius.circular(17),
        child: SizedBox(
          height: 285,
          width: double.infinity,
          child: FlutterMap(
            options: MapOptions(
              initialCenter: _mapCenter,
              initialZoom: 14,
              minZoom: 3,
              maxZoom: 19,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.shafarah.app',
              ),
              MarkerLayer(markers: _mapMarkers),
              RichAttributionWidget(
                attributions: [
                  TextSourceAttribution(
                    '© OpenStreetMap contributors',
                    onTap: () {},
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 9),
      Row(
        children: [
          const Icon(Icons.info_outline, color: Colors.white70, size: 14),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              sharing
                  ? 'Lokasi Anda sedang dibagikan kepada anggota perjalanan.'
                  : 'Aktifkan GPS untuk membagikan lokasi Anda.',
              style: const TextStyle(color: Colors.white70, fontSize: 10),
            ),
          ),
        ],
      ),
    ])),
    const SizedBox(height: 20),
    Row(children: [const Expanded(child: Text('Perjalanan saya', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15))), TextButton.icon(onPressed: busy ? null : _createTrip, icon: const Icon(Icons.add), label: const Text('Buat'))]),
    if (loading) const Center(child: CircularProgressIndicator()),
    if (error != null) Text(error!, style: const TextStyle(color: C.coral, fontSize: 11)),
    if (!loading && trips.isEmpty) const EmptyHint(icon: Icons.groups_outlined, title: 'Belum ada perjalanan', description: 'Buat lingkar perjalanan untuk mulai mengundang keluarga.'),
    for (final trip in trips) ListTile(contentPadding: EdgeInsets.zero, leading: const CircleAvatar(backgroundColor: C.soft, child: Icon(Icons.route, color: C.green)), title: Text('${trip['name']}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)), subtitle: Text('Peran: ${trip['role'] ?? 'anggota'}', style: const TextStyle(fontSize: 10)), trailing: Radio<int>(value: int.tryParse('${trip['id']}') ?? -1, groupValue: tripId, onChanged: (v) async { setState(() { tripId = v; sharing = false; }); await _loadMembers(); })),
    if (invitations.isNotEmpty) ...[const SizedBox(height: 10), const Text('Undangan masuk', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)), for (final invite in invitations) AppCard(Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${invite['tripName']}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)), Text('Dari ${invite['invitedByName']}', style: const TextStyle(color: C.muted, fontSize: 10))])), TextButton(onPressed: () => _acceptInvitation(invite), child: const Text('Terima'))]))],
    const SizedBox(height: 12),
    Heading('Anggota perjalanan', action: 'Undang', onAction: _invite),
    for (final member in members) AppCard(Row(children: [CircleAvatar(backgroundColor: C.soft, foregroundColor: C.green, child: Text('${member['name'] ?? '?'}'.characters.first.toUpperCase())), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${member['name']}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)), Text('${member['role']} · ${member['isSharing'] == 1 || member['isSharing'] == true ? 'Berbagi lokasi' : 'Lokasi privat'}', style: const TextStyle(color: C.muted, fontSize: 10)), if (member['latitude'] != null && member['longitude'] != null) Text('${member['latitude']} · ${member['longitude']}', style: const TextStyle(color: C.muted, fontSize: 9))])), Icon(member['isSharing'] == 1 || member['isSharing'] == true ? Icons.location_on : Icons.location_off, color: C.green)])),
    const SizedBox(height: 8),
    const AppCard(Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(Icons.privacy_tip_outlined, color: C.sage), SizedBox(width: 10), Expanded(child: Text('Lokasi hanya dibagikan saat tombol GPS aktif. Matikan kapan saja untuk menghentikan pembaruan lokasi.', style: TextStyle(color: C.muted, fontSize: 10, height: 1.5)))])),
  ]);
}
