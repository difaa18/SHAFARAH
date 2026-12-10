import 'package:flutter_secure_storage/flutter_secure_storage.dart';
class SessionStore { static const _storage=FlutterSecureStorage(); static Future<void> saveToken(String token)=>_storage.write(key:'access_token',value:token); static Future<String?> readToken()=>_storage.read(key:'access_token'); static Future<void> clear()=>_storage.delete(key:'access_token'); }
