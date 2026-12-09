import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/app_env.dart';

class BackendBootstrap {
  const BackendBootstrap._();

  static Future<void> initialize() async {
    if (!AppEnv.isDemoMode) {
      await Supabase.initialize(
        url: AppEnv.supabaseUrl,
        publishableKey: AppEnv.supabasePublishableKey,
      );
    }

    try {
      await Firebase.initializeApp();
    } catch (e) {
      // Allows local Demo Mode builds when google-services.json is not yet added.
      debugPrint('Firebase skipped in local/demo environment: $e');
    }
  }
}
