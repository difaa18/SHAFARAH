import 'package:socket_io_client/socket_io_client.dart' as io;
import '../core/app_config.dart';

class LocationSocket {
  LocationSocket(this.config);
  final AppConfig config;
  io.Socket? _socket;

  void connect(String token) {
    _socket ??= io.io(config.socketUrl, io.OptionBuilder().setTransports(['websocket']).disableAutoConnect().setAuth({'token': token}).build());
    _socket!.connect();
  }
  void joinJourney(String journeyId) => _socket?.emit('location:join', {'journeyId': journeyId});
  void share({required String journeyId, required double latitude, required double longitude, required double accuracy}) {
    _socket?.emit('location:update', {'journeyId': journeyId, 'latitude': latitude, 'longitude': longitude, 'accuracy': accuracy});
  }
  void stop(String journeyId) => _socket?.emit('location:stop', {'journeyId': journeyId});
  void onLocation(void Function(Map<String, dynamic>) callback) => _socket?.on('location:updated', (data) => callback(Map<String, dynamic>.from(data)));
  void onSnapshot(void Function(List<Map<String,dynamic>>) callback) => _socket?.on('location:snapshot', (data) { final raw=Map<String,dynamic>.from(data); callback((raw['locations'] as List? ?? []).map((e)=>Map<String,dynamic>.from(e as Map)).toList()); });
  void disconnect() { _socket?.disconnect(); _socket?.dispose(); _socket = null; }
}
