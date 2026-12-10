import '../core/app_config.dart';
import '../repositories/repositories.dart';
import 'api_client.dart';
import 'secure_token_store.dart';

class AuthGateway {
  AuthGateway._() {
    config = AppConfig.fromEnvironment();
    tokenStore = SecureTokenStore();
    api = ApiClient(config: config, tokenStore: tokenStore);
    repository = ApiAuthRepository(api, tokenStore);
  }

  static final AuthGateway instance = AuthGateway._();
  late final AppConfig config;
  late final SecureTokenStore tokenStore;
  late final ApiClient api;
  late final ApiAuthRepository repository;
}
