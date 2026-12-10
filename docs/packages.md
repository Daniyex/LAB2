# Package review

| Package | Purpose / verdict |
|---|---|
| http | Official Dart HTTP client; supports Android, iOS, web and desktop; lightweight dependency. |
| provider | Widely used Flutter state-management package; simple ChangeNotifier integration. |
| shared_preferences | Flutter plugin for non-sensitive key-value settings; do not store secrets here. |
| flutter_secure_storage | Secure platform-backed storage for authentication tokens; requires platform configuration. |
| path_provider | Provides application directories; intended for persistent app files. |
| image_picker | Official Flutter plugin to pick images from the gallery or camera. |
| permission_handler | Handles runtime permissions; platform-specific permission declarations are required. |
| url_launcher | Opens web, mail, and telephone links through platform handlers. |
| package_info_plus | Reads app version and build metadata from the installed package. |
| flutter_lints | Recommended lint rules for Flutter projects; development-only dependency. |

Before submission, verify the exact latest release date, publisher, supported platforms and transitive dependency tree for each installed version using `flutter pub deps` and pub.dev.
