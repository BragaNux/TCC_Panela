import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../features/notifications/data/notification_repository.dart';
import '../../features/notifications/presentation/notification_router.dart';
import '../network/api_client.dart';

/// Notificações push (Firebase Cloud Messaging).
///
/// - O backend grava cada notificação e manda o push pros aparelhos
///   registrados (`POST /api/notifications/devices`); aqui o app registra o
///   token depois do login e o tira no logout.
/// - App fechado ou em segundo plano: o próprio Android mostra a notificação
///   (canal [channelId], ícone `ic_notification`). App aberto: o FCM não
///   mostra nada sozinho, então ela aparece via `flutter_local_notifications`.
/// - Tocar a notificação abre o destino do tipo dela ([NotificationRouter]:
///   despesa em Despesas, alerta no Planejamento, amizade em Amigos...) e já
///   marca a notificação como lida.
///
/// Sem `Firebase.initializeApp` (testes de widget, máquina sem
/// `google-services.json`), tudo aqui vira no-op.
class PushService {
  PushService._();

  static final instance = PushService._();

  /// Canal Android das notificações do app (o backend manda com este id).
  static const channelId = 'panela_novidades';

  /// Chave do `MaterialApp`: abrir a panela a partir de um toque na
  /// notificação, fora de qualquer `BuildContext`.
  final navigatorKey = GlobalKey<NavigatorState>();

  /// Conta os push recebidos com o app aberto: o Início escuta pra atualizar
  /// o saldo e o ponto do sino na hora, sem esperar a pessoa trocar de aba.
  final received = ValueNotifier<int>(0);

  final _local = FlutterLocalNotificationsPlugin();
  final _api = ApiClient();
  bool _ready = false;
  StreamSubscription<String>? _tokenRefresh;

  bool get _available => Firebase.apps.isNotEmpty;

  /// Chamado uma vez no `main`, depois do `Firebase.initializeApp`.
  Future<void> init() async {
    if (!_available || _ready) return;
    _ready = true;

    await _local.initialize(
      settings: const InitializationSettings(android: AndroidInitializationSettings('ic_notification')),
      onDidReceiveNotificationResponse: (response) => _openPayload(response.payload),
    );
    await _local
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            channelId,
            'Novidades das panelas',
            description: 'Despesas novas, convites e acertos das suas panelas.',
            importance: Importance.high,
          ),
        );

    FirebaseMessaging.onMessage.listen(_showForeground);
    FirebaseMessaging.onMessageOpenedApp.listen((m) => _open(m.data));
  }

  /// Depois do login (ou ao abrir o app já logado): pede permissão (Android
  /// 13+), manda o token pro backend e trata a notificação que abriu o app.
  Future<void> registerDevice() async {
    if (!_available) return;
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      final token = await messaging.getToken();
      if (token != null) await _send(token);
      _tokenRefresh ??= messaging.onTokenRefresh.listen(_send);

      final initial = await messaging.getInitialMessage();
      if (initial != null) _open(initial.data);

      // App fechado aberto pelo toque numa notificação que ESTE app mostrou
      // (push que chegou com o app aberto): o plugin não chama o callback de
      // toque nesse caso, só deixa o aviso aqui. Era o "às vezes não abre
      // nada" do convite (autor, 31/10).
      final launch = await _local.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) _openPayload(launch!.notificationResponse?.payload);
    } catch (e) {
      // Sem push o app continua funcionando (as notificações seguem na tela
      // Novidades); não vale derrubar o login por isso.
      debugPrint('Push: não foi possível registrar o aparelho ($e)');
    }
  }

  /// No logout, antes de apagar a sessão (a chamada precisa do token de
  /// acesso): o aparelho para de receber push desta conta.
  Future<void> unregisterDevice() async {
    if (!_available) return;
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        await _api.post('/api/notifications/devices/remove', {'token': token}).timeout(const Duration(seconds: 4));
      }
    } catch (e) {
      debugPrint('Push: não foi possível tirar o aparelho ($e)');
    }
  }

  Future<void> _send(String token) async {
    try {
      await _api.post('/api/notifications/devices', {
        'token': token,
        'platform': defaultTargetPlatform.name.toLowerCase(),
      });
    } catch (e) {
      debugPrint('Push: falha ao registrar o token ($e)');
    }
  }

  /// App aberto: o FCM não mostra nada sozinho. Mostra igual ao Android com
  /// o app fechado, mas com o texto inteiro ao expandir (`BigTextStyle`) e o
  /// nome da panela embaixo; o toque leva os dados da notificação junto.
  void _showForeground(RemoteMessage message) {
    received.value++;
    final notification = message.notification;
    if (notification == null) return;
    final body = notification.body ?? '';
    final grupo = message.data['grupoNome'];
    _local.show(
      id: message.messageId?.hashCode ?? DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: notification.title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          'Novidades das panelas',
          icon: 'ic_notification',
          color: const Color(0xFF0E6B4D),
          importance: Importance.high,
          priority: Priority.high,
          subText: grupo,
          styleInformation: BigTextStyleInformation(body, contentTitle: notification.title, summaryText: grupo),
        ),
      ),
      payload: jsonEncode(message.data),
    );
  }

  void _openPayload(String? payload) {
    if (payload == null || payload.isEmpty) return;
    try {
      final data = (jsonDecode(payload) as Map<String, dynamic>).map((k, v) => MapEntry(k, '$v'));
      _open(data);
    } catch (_) {
      // Payload antigo (só o id da panela, antes de 29/10).
      _open({'groupId': payload});
    }
  }

  void _open(Map<String, dynamic> data) {
    final id = data['notificationId'] as String?;
    if (id != null && id.isNotEmpty) {
      unawaited(NotificationRepository().markRead(ids: [id]).catchError((_) {}));
    }
    _whenNavigatorReady((navigator) {
      NotificationRouter.open(navigator, type: data['type'] as String? ?? '', groupId: data['groupId'] as String?);
    });
  }

  /// O toque pode chegar antes de a primeira tela existir (app abrindo):
  /// espera alguns quadros pelo navegador em vez de perder o destino.
  void _whenNavigatorReady(void Function(NavigatorState navigator) action, [int tries = 0]) {
    final navigator = navigatorKey.currentState;
    if (navigator != null) {
      action(navigator);
      return;
    }
    if (tries > 60) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _whenNavigatorReady(action, tries + 1));
    WidgetsBinding.instance.scheduleFrame();
  }
}
