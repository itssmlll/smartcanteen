import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/app_env.dart';

class FcmNotificationService {
  const FcmNotificationService();

  bool get isFirebaseReady => Firebase.apps.isNotEmpty;

  Future<String?> initializeAndRegisterToken({String? userId}) async {
    if (!isFirebaseReady) {
      debugPrint(
        '[FCM] Firebase belum diinisialisasi. Lewati registrasi token push.',
      );
      return null;
    }

    final messaging = FirebaseMessaging.instance;
    final settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      debugPrint('[FCM] Izin notifikasi ditolak pengguna.');
      return null;
    }

    final token = await messaging.getToken();
    if (token != null && !AppEnv.isDemoMode && userId != null) {
      try {
        await Supabase.instance.client.from('user_fcm_tokens').upsert({
          'user_id': userId,
          'fcm_token': token,
          'platform': defaultTargetPlatform.name,
          'updated_at': DateTime.now().toIso8601String(),
        });
      } catch (e) {
        debugPrint('[FCM] Gagal menyimpan token ke Supabase: $e');
      }
    }

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint(
        '[FCM Foreground] ${message.notification?.title ?? "Notifikasi"}: ${message.notification?.body ?? ""}',
      );
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('[FCM Opened] payload=${message.data}');
    });

    return token;
  }
}

final fcmNotificationServiceProvider = Provider<FcmNotificationService>(
  (ref) => const FcmNotificationService(),
);
