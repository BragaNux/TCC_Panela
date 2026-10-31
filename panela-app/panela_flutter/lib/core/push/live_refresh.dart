import 'package:flutter/widgets.dart';

import 'push_service.dart';

/// Telas que se atualizam sozinhas (autor, 31/10: "amigos não atualizou
/// quando aceitaram o convite"). Chama [onLiveRefresh] quando:
///
/// - chega um push com o app aberto (outra pessoa aceitou, lançou, acertou);
/// - o app volta do segundo plano (a pessoa foi no WhatsApp e voltou).
///
/// Duas chamadas seguidas em menos de [_gap] viram uma só: push e retorno ao
/// app costumam vir juntos quando a pessoa toca a notificação.
mixin LiveRefresh<T extends StatefulWidget> on State<T> {
  static const _gap = Duration(seconds: 3);

  late final _LifecycleListener _lifecycle = _LifecycleListener(_onResume);
  DateTime _last = DateTime.fromMillisecondsSinceEpoch(0);

  /// [fromPush]: veio de um push (não do retorno ao app).
  void onLiveRefresh({required bool fromPush});

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(_lifecycle);
    PushService.instance.received.addListener(_onPush);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(_lifecycle);
    PushService.instance.received.removeListener(_onPush);
    super.dispose();
  }

  void _onPush() => _fire(fromPush: true);

  void _onResume() => _fire(fromPush: false);

  void _fire({required bool fromPush}) {
    if (!mounted) return;
    final now = DateTime.now();
    if (now.difference(_last) < _gap) return;
    _last = now;
    onLiveRefresh(fromPush: fromPush);
  }
}

class _LifecycleListener with WidgetsBindingObserver {
  _LifecycleListener(this.onResume);

  final VoidCallback onResume;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) onResume();
  }
}
