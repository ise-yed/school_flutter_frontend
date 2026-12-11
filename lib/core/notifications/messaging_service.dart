import 'dart:async';
import 'dart:convert';
import 'dart:ui' show DartPluginRegistrant;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:school_flutter_frontend/core/constants/app_setting.dart';
import 'package:school_flutter_frontend/core/widgets/notification_bell_button.dart';
import 'package:school_flutter_frontend/features/profile/screens/notification_screen.dart';
import 'package:school_flutter_frontend/features/profile/service/profile_service.dart';
import 'package:school_flutter_frontend/firebase_options.dart';

import 'foreground_notifier.dart';

const String kAllUsersTopic = 'all_user';

String userTopic(String userId) => 'user_$userId';

// VAPID Public Key (Firebase Console -> Cloud Messaging -> Web Push certificates)
const String kWebVapidKey =
    'BBH011rqC1c9m5qrhU3ooQ7ukE2DhwAeKkfI2hpRIG1EE2Myt2M4pMJ5757TLO_ZiOay44KaTzCrNhIFjpP0HA8';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    DartPluginRegistrant.ensureInitialized();
  } catch (_) {}

  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (_) {}

  if (message.notification == null) {
    try {
      await ForegroundNotifier.init();
      final data = Map<String, dynamic>.from(message.data);
      final title = _titleFromData(data, fallback: 'پیام جدید');
      final body = _bodyFromData(data, fallback: data.toString());
      if (title.isEmpty && body.isEmpty) return;
      await ForegroundNotifier.show(
        title: title,
        body: body,
        payload: data.isNotEmpty ? jsonEncode(data) : null,
      );
    } catch (_) {}
  }
}

class MessagingService {
  MessagingService._();

  static final MessagingService instance = MessagingService._();

  FirebaseMessaging? get _fcm =>
      Firebase.apps.isNotEmpty ? FirebaseMessaging.instance : null;

  bool _initialized = false;
  bool _launchHandled = false;

  String? _lastSentToken;
  int _sendRetry = 0;
  Timer? _sendRetryTimer;

  final Map<String, int> _topicRetry = {};
  final Map<String, DateTime> _recentlyShownMessageTimestamps = {};
  final Duration _dedupWindow = const Duration(seconds: 5);

  Future<void> initialize() async {
    if (_initialized) return;

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
    } catch (_) {}

    final fcm = _fcm;
    if (fcm == null) return;

    await ForegroundNotifier.init(onTap: _onLocalNotificationTap);

    final launchPayload = await ForegroundNotifier.getLaunchPayload();
    if (!_launchHandled && launchPayload != null && launchPayload.isNotEmpty) {
      _launchHandled = true;
      _handlePayload(launchPayload);
    }

    if (!kIsWeb) {
      await fcm.requestPermission(alert: true, badge: true, sound: true);
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      await fcm.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      unawaited(_sendCurrentTokenToBackendIfAny());
    }

    fcm.onTokenRefresh.listen((_) async {
      await syncTokenToServer(promptOnWeb: false);
      ensureBaseSubscriptions();
    });

    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      await _handleForegroundMessage(message);
      debugPrint('FCM onMessage id=${message.messageId}');
    });

    FirebaseMessaging.onMessageOpenedApp.listen(_handleRemoteTap);

    try {
      final initial = await fcm.getInitialMessage();
      if (!_launchHandled && initial != null) {
        _launchHandled = true;
        _handleRemoteTap(initial);
      }
    } catch (_) {}

    _initialized = true;
    ensureBaseSubscriptions();
  }

  bool _shouldShowNotification(RemoteMessage message) {
    final idCandidates = <String?>[
      message.messageId,
      message.data['message_id']?.toString(),
      message.data['id']?.toString(),
      message.data['notification_id']?.toString(),
    ];
    final id = idCandidates.firstWhere(
      (e) => e != null && e.trim().isNotEmpty,
      orElse: () => null,
    );

    if (id == null) return true;

    final now = DateTime.now();
    _recentlyShownMessageTimestamps.removeWhere(
      (k, v) => now.difference(v) > const Duration(minutes: 5),
    );

    final prev = _recentlyShownMessageTimestamps[id];
    if (prev != null && now.difference(prev) < _dedupWindow) {
      debugPrint('Skipping duplicate notification for id=$id');
      return false;
    }

    _recentlyShownMessageTimestamps[id] = now;
    return true;
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final data = Map<String, dynamic>.from(message.data);
    final notification = message.notification;

    final title = _titleFromData(data, fallback: notification?.title ?? '');
    final body = _bodyFromData(data, fallback: notification?.body ?? '');

    if (title.isEmpty && body.isEmpty) return;

    unawaited(refreshUnreadNotificationsCount());

    if (_shouldShowNotification(message)) {
      await ForegroundNotifier.show(
        title: title,
        body: body,
        payload: data.isNotEmpty ? jsonEncode(data) : null,
      );
    }
  }

  void _handleRemoteTap(RemoteMessage message) {
    _openNotificationInbox();
  }

  void _onLocalNotificationTap(String? payload) {
    if (payload == null || payload.trim().isEmpty) {
      _openNotificationInbox();
      return;
    }
    _handlePayload(payload);
  }

  void _handlePayload(String payload) {
    _openNotificationInbox();
  }

  void _openNotificationInbox() {
    try {
      if (!isLogin.value || currentUserModel.schoolId == null) return;
      navigatorKey.currentState?.push(
        MaterialPageRoute(builder: (_) => const NotificationScreen()),
      );
    } catch (_) {}
  }

  Future<String?> getToken({bool promptOnWeb = false}) async {
    final fcm = _fcm;
    if (fcm == null) return null;

    if (kIsWeb) {
      if (promptOnWeb) {
        final ok = await ForegroundNotifier.ensurePermission();
        if (!ok) return null;
      } else {
        return null;
      }

      final token = await fcm.getToken(vapidKey: kWebVapidKey);
      if (token != null && token.isNotEmpty) {
        unawaited(syncTokenToServer(promptOnWeb: false));
      }
      return token;
    }

    final token = await fcm.getToken();
    if (token != null && token.isNotEmpty) {
      unawaited(syncTokenToServer(promptOnWeb: false));
    }
    return token;
  }

  Future<void> _sendCurrentTokenToBackendIfAny() async {
    final fcm = _fcm;
    if (fcm == null) return;
    try {
      final token = await fcm.getToken();
      if (token == null || token.isEmpty) return;
      final deviceType = kIsWeb
          ? 'web'
          : (defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android');
      await ProfileService().updateFirebaseToken(
        firebaseToken: token,
        deviceType: deviceType,
      );
      _lastSentToken = token;
    } catch (_) {}
  }

  void ensureBaseSubscriptions() {
    _trySubscribe(kAllUsersTopic);
  }

  void onLogin(String userId) {
    if (_fcm == null) return;
    _lastSentToken = null;
    ensureBaseSubscriptions();
    _trySubscribe(userTopic(userId));
    unawaited(syncTokenToServer(promptOnWeb: kIsWeb, force: true));
  }

  void onLogout(String userId) {
    _sendRetryTimer?.cancel();
    _sendRetryTimer = null;
    _lastSentToken = null;
    if (_fcm == null) return;
    _tryUnsubscribe(userTopic(userId));
  }

  void _trySubscribe(String topic) {
    final fcm = _fcm;
    if (kIsWeb || fcm == null) return;
    unawaited(
      fcm
          .getToken()
          .then((token) {
            if (token == null || token.isEmpty) {
              _scheduleRetry(topic);
              return;
            }

            unawaited(
              fcm
                  .subscribeToTopic(topic)
                  .then((_) {
                    _topicRetry[topic] = 0;
                  })
                  .catchError((_) {
                    _scheduleRetry(topic);
                  }),
            );
          })
          .catchError((_) {
            _scheduleRetry(topic);
          }),
    );
  }

  void _tryUnsubscribe(String topic) {
    final fcm = _fcm;
    if (kIsWeb || fcm == null) return;

    unawaited(
      fcm.getToken().then((token) {
        if (token == null || token.isEmpty) return;
        unawaited(fcm.unsubscribeFromTopic(topic));
      }),
    );
  }

  void _scheduleRetry(String topic) {
    final current = _topicRetry[topic] ?? 0;
    final next = (current + 1).clamp(1, 5);
    _topicRetry[topic] = next;
    Timer(Duration(seconds: 2 * next), () => _trySubscribe(topic));
  }

  Future<void> syncTokenToServer({
    bool promptOnWeb = false,
    bool force = false,
  }) async {
    final fcm = _fcm;
    if (fcm == null) return;

    try {
      String? token;

      if (kIsWeb) {
        if (promptOnWeb) {
          final ok = await ForegroundNotifier.ensurePermission();
          if (!ok) return;
        } else {
          return;
        }
        token = await fcm.getToken(vapidKey: kWebVapidKey);
      } else {
        token = await fcm.getToken();
      }

      if (token == null || token.isEmpty) return;
      if (!force && _lastSentToken == token) return;

      final deviceType = kIsWeb
          ? 'web'
          : (defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android');

      await ProfileService().updateFirebaseToken(
        firebaseToken: token,
        deviceType: deviceType,
      );

      _lastSentToken = token;
      _sendRetry = 0;
      _sendRetryTimer?.cancel();
      _sendRetryTimer = null;
    } catch (_) {
      _scheduleSendRetry(promptOnWeb: promptOnWeb);
    }
  }

  void _scheduleSendRetry({required bool promptOnWeb}) {
    _sendRetry = (_sendRetry + 1).clamp(1, 5);
    _sendRetryTimer?.cancel();
    _sendRetryTimer = Timer(Duration(seconds: 2 * _sendRetry), () {
      unawaited(syncTokenToServer(promptOnWeb: promptOnWeb));
    });
  }
}

final messagingService = MessagingService.instance;

String _titleFromData(Map<String, dynamic> data, {required String fallback}) {
  final v = (data['title'] ?? data['name'] ?? '').toString();
  return v.trim().isEmpty ? fallback : v;
}

String _bodyFromData(Map<String, dynamic> data, {required String fallback}) {
  final v = (data['body'] ?? data['description'] ?? data['message'] ?? '')
      .toString();
  return v.trim().isEmpty ? fallback : v;
}
