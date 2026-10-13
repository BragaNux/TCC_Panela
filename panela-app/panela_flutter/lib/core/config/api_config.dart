import 'package:flutter/foundation.dart';

/// Base URL da API. Em dev aponta pro backend local (subido via
/// `docker-compose.dev.yml`, porta 8080) — o emulador Android não enxerga
/// `localhost` da própria máquina host, precisa do alias especial
/// `10.0.2.2`; Chrome/desktop/iOS simulator usam `localhost` direto.
class ApiConfig {
  const ApiConfig._();

  static const _devPort = 8080;

  /// Sobrescreve a URL em tempo de build:
  /// `flutter build apk --dart-define=PANELA_API_URL=http://192.168.0.10:8080`.
  /// Útil quando outro programa do host ocupa `127.0.0.1:8080` (o `10.0.2.2`
  /// do emulador cai nele, ver PROGRESS.md) ou pra testar num celular real.
  static const _override = String.fromEnvironment('PANELA_API_URL');

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    if (kIsWeb) return 'http://localhost:$_devPort';
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'http://10.0.2.2:$_devPort',
      _ => 'http://localhost:$_devPort',
    };
  }
}
