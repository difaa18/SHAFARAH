# Frontend file change list

## Replaced / modified
- `pubspec.yaml`: Provider, Dio, secure storage, Socket.IO, Geolocator, Google Maps, intl dependencies.
- `lib/main.dart`: dependency setup and providers.
- `lib/core/app.dart`, `lib/core/theme.dart`: app theme and Material 3.
- `lib/screens/splash_screen.dart`: restore saved session before routing.
- `lib/screens/login_screen.dart`, `register_screen.dart`: API-backed authentication and error/loading states.
- `lib/screens/main_shell.dart`: app navigation.
- `lib/screens/dashboard_screen.dart`: itinerary data through provider, loading/error/empty.
- `lib/screens/explore_screen.dart`: API/mock train and hotel listings.
- `lib/screens/family_screen.dart`: consent, Geolocator and Google Maps UI.
- `lib/screens/budget_screen.dart`: API/mock expenses, category budget, exchange rate.
- `lib/screens/crowd_screen.dart`: live API/mock crowd reports and report form.
- `lib/screens/itinerary_screen.dart`: itinerary CRUD.
- `lib/screens/documents_screen.dart`, `manasik_screen.dart`: repository-driven content.
- `lib/screens/profile_screen.dart`: profile and logout.
- `lib/models/app_models.dart`: typed JSON models for all domains.
- `lib/services/api_client.dart`: Dio, bearer token interceptor, refresh and Indonesian errors.
- `lib/services/secure_token_store.dart`: secure token storage.
- `lib/services/location_socket.dart`: Socket.IO client events.
- `lib/providers/app_providers.dart`: ChangeNotifier providers.
- `lib/repositories/repositories.dart`: API and mock repositories.
- `android/app/src/main/AndroidManifest.xml`: internet and location permissions, Google Maps placeholder.
- `ios/Runner/Info.plist.location-fragment`: location usage keys to merge into Info.plist.

## Added
- `lib/core/app_config.dart`: compile-time API/mock configuration.
- `lib/providers/`, `lib/repositories/`, `lib/services/`.
- `CHANGELOG_FILES.md`: this file.

## Removed
- Old inline demo-only implementations in replaced screen files. The earlier three-field `Agenda`, `Member`, and `Cost` model definitions are replaced by domain models. No `.dart_tool`, `build`, or `.idea` files are included.
