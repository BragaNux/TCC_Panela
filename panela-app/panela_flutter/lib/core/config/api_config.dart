import 'package:flutter/foundation.dart';

/// Base URL da API. Em dev aponta pro backend local (subido via
/// `docker-compose.dev.yml`, porta 8080) — o emulador Android não enxerga
/// `localhost` da própria máquina host, precisa do alias especial
/// `10.0.2.2`; Chrome/desktop/iOS simulator usam `localhost` direto.
class ApiConfig {
  const ApiConfig._();

  static const _devPort = 8080;

  static String get baseUrl {
    if (kIsWeb) return 'http://localhost:$_devPort';
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'http://10.0.2.2:$_devPort',
      _ => 'http://localhost:$_devPort',
    };
  }
}
