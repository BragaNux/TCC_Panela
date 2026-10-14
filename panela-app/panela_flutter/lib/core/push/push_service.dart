import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../features/groups/presentation/screens/group_detail_screen.dart';
import '../network/api_client.dart';

/// Notificações push (Firebase Cloud Messaging).
///
/// - O backend grava cada notificação e manda o push pros aparelhos
///   registrados (`POST /api/notifications/devices`); aqui o app registra o
///   token depois do login e o tira no logout.
/// - App fechado ou em segundo plano: o próprio Android mostra a notificação
///   (canal [channelId], ícone `ic_notification`). App aberto: o FCM não
///   mostra nada sozinho, então ela aparece via `flutter_local_notifications`.
/// - Tocar a notificação de uma panela abre a panela.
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
      onDidReceiveNotificationResponse: (response) => _openGroup(response.payload),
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
    FirebaseMessaging.onMessageOpenedApp.listen((m) => _openGroup(m.data['groupId']));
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
      if (initial != null) _openGroup(initial.data['groupId']);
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

  void _showForeground(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;
    _local.show(
      id: message.messageId?.hashCode ?? DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: notification.title,
      body: notification.body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          'Novidades das panelas',
          icon: 'ic_notification',
          color: Color(0xFF0E6B4D),
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      payload: message.data['groupId'],
    );
  }

  void _openGroup(String? groupId) {
    if (groupId == null || groupId.isEmpty) return;
    navigatorKey.currentState?.push(
      MaterialPageRoute(builder: (_) => GroupDetailScreen(groupId: groupId)),
    );
  }
}
