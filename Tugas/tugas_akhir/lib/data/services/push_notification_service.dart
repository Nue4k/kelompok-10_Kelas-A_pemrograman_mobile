import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../firebase_options.dart';
import '../firestore_paths.dart';
import '../models/models.dart';

/// Handler pesan FCM saat aplikasi berada di background atau terminated.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
}

/// Mengelola izin notifikasi, token FCM, langganan topic agensi/role,
/// dan tampilan notifikasi lokal ketika aktivitas baru masuk.
class PushNotificationService {
  PushNotificationService({
    FirebaseFirestore? firestore,
    this.enabled = true,
  }) : _db = firestore;

  /// Konstruktor non-aktif untuk environment test atau platform non-mobile.
  factory PushNotificationService.noop() =>
      PushNotificationService(enabled: false);

  static const _channelId = 'creaflow_notifications';
  static const _channelName = 'Notifikasi CreaFlow';
  static const _channelDesc =
      'Pemberitahuan tugas, progres, dan tinjauan di agensi CreaFlow.';

  final FirebaseFirestore? _db;
  final bool enabled;

  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  String? _currentToken;
  List<String> _subscribedTopics = const [];
  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onOpenedSub;
  StreamSubscription<String>? _tokenRefreshSub;
  void Function(String? taskId)? _onNotificationTap;

  bool get _isSupportedPlatform {
    if (kIsWeb) return true;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
  }

  /// Daftar topic FCM berdasarkan agensi & role akun.
  static List<String> topicsForUser(AppUser user) {
    final safeAgency = _sanitizeTopicPart(user.agencyId);
    if (safeAgency.isEmpty) return const [];
    return [
      'agency_$safeAgency',
      'agency_${safeAgency}_${user.role.value}',
    ];
  }

  static String _sanitizeTopicPart(String raw) =>
      raw.replaceAll(RegExp(r'[^a-zA-Z0-9\-_.~%]'), '_');

  /// Menyusun judul dan isi notifikasi lokal dari sebuah [Activity].
  static ({String title, String body}) formatActivity(Activity activity) {
    return switch (activity.type) {
      ActivityType.submissionSent => (
        title: 'Progres Baru Dikirim',
        body: 'Tim mengirim pembaruan "${activity.subject}".',
      ),
      ActivityType.submissionReviewed => (
        title: 'Tinjauan Project Manager',
        body: 'PM meninjau progres "${activity.subject}".',
      ),
      ActivityType.taskCreated => (
        title: 'Tugas Baru Dibuat',
        body: 'Tugas "${activity.subject}" ditambahkan untukmu.',
      ),
      ActivityType.workspaceCreated => (
        title: 'Workspace Baru',
        body: 'Workspace "${activity.subject}" baru saja dibuat.',
      ),
    };
  }

  Future<void> initialize({
    required void Function(String? taskId) onNotificationTap,
  }) async {
    _onNotificationTap = onNotificationTap;
    if (!enabled || !_isSupportedPlatform || _initialized) return;
    _initialized = true;

    try {
      if (!kIsWeb) {
        const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
        const darwinInit = DarwinInitializationSettings();
        await _local.initialize(
          settings: const InitializationSettings(
            android: androidInit,
            iOS: darwinInit,
            macOS: darwinInit,
          ),
          onDidReceiveNotificationResponse: (response) {
            _onNotificationTap?.call(response.payload);
          },
        );

        final androidPlugin = _local.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        await androidPlugin?.createNotificationChannel(
          const AndroidNotificationChannel(
            _channelId,
            _channelName,
            description: _channelDesc,
            importance: Importance.high,
          ),
        );
        await androidPlugin?.requestNotificationsPermission();
      }

      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      _onMessageSub = FirebaseMessaging.onMessage.listen(_onForegroundMessage);
      _onOpenedSub = FirebaseMessaging.onMessageOpenedApp.listen(
        _onMessageOpened,
      );

      final initial = await messaging.getInitialMessage();
      if (initial != null) {
        _onMessageOpened(initial);
      }
    } catch (_) {
      // Abaikan kegagalan inisialisasi FCM (mis. emulator tanpa Play Services).
    }
  }

  Future<void> syncUserSession(AppUser user) async {
    if (!enabled || !_isSupportedPlatform || user.id.isEmpty) return;
    final db = _db ?? FirebaseFirestore.instance;
    try {
      final messaging = FirebaseMessaging.instance;
      final token = await messaging.getToken();
      if (token != null && token.isNotEmpty) {
        _currentToken = token;
        await FirestorePaths.userDoc(db, user.id).update({
          'fcmTokens': FieldValue.arrayUnion([token]),
        });
      }

      await _tokenRefreshSub?.cancel();
      _tokenRefreshSub = messaging.onTokenRefresh.listen((newToken) async {
        _currentToken = newToken;
        try {
          await FirestorePaths.userDoc(db, user.id).update({
            'fcmTokens': FieldValue.arrayUnion([newToken]),
          });
        } catch (_) {}
      });

      if (!kIsWeb) {
        final nextTopics = topicsForUser(user);
        for (final oldTopic in _subscribedTopics) {
          if (!nextTopics.contains(oldTopic)) {
            await messaging.unsubscribeFromTopic(oldTopic);
          }
        }
        for (final topic in nextTopics) {
          if (!_subscribedTopics.contains(topic)) {
            await messaging.subscribeToTopic(topic);
          }
        }
        _subscribedTopics = nextTopics;
      }
    } catch (_) {}
  }

  Future<void> clearSession(String uid) async {
    await _tokenRefreshSub?.cancel();
    _tokenRefreshSub = null;
    if (!enabled || !_isSupportedPlatform) {
      _subscribedTopics = const [];
      _currentToken = null;
      return;
    }

    try {
      final messaging = FirebaseMessaging.instance;
      if (!kIsWeb) {
        for (final topic in _subscribedTopics) {
          await messaging.unsubscribeFromTopic(topic);
        }
      }
      _subscribedTopics = const [];

      final token = _currentToken;
      _currentToken = null;
      if (token != null && token.isNotEmpty && uid.isNotEmpty) {
        final db = _db ?? FirebaseFirestore.instance;
        await FirestorePaths.userDoc(db, uid).update({
          'fcmTokens': FieldValue.arrayRemove([token]),
        });
      }
    } catch (_) {}
  }

  Future<void> showActivityNotification(Activity activity) async {
    if (!enabled || kIsWeb || !_isSupportedPlatform) return;
    final formatted = formatActivity(activity);
    await _showLocal(
      id: activity.id.hashCode,
      title: formatted.title,
      body: formatted.body,
      payload: activity.taskId,
    );
  }

  Future<void> _onForegroundMessage(RemoteMessage message) async {
    final title = message.notification?.title ?? 'CreaFlow';
    final body = message.notification?.body ?? '';
    if (body.isEmpty && message.notification == null) return;
    final taskId = message.data['taskId'] as String?;
    await _showLocal(
      id: message.hashCode,
      title: title,
      body: body,
      payload: taskId,
    );
  }

  void _onMessageOpened(RemoteMessage message) {
    final taskId = message.data['taskId'] as String?;
    _onNotificationTap?.call(taskId);
  }

  Future<void> _showLocal({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    try {
      await _local.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDesc,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        payload: payload,
      );
    } catch (_) {}
  }

  void dispose() {
    _onMessageSub?.cancel();
    _onOpenedSub?.cancel();
    _tokenRefreshSub?.cancel();
  }
}
