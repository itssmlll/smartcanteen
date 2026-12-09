import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/constants/app_env.dart';
import '../datasources/demo_seed_data.dart';
import '../models/app_user_profile.dart';
import '../models/user_role.dart';

abstract class AuthRepository {
  Future<AppUserProfile?> restoreSession();
  Future<AppUserProfile> signInWithEmail({
    required String email,
    required String password,
  });
  Future<AppUserProfile> signInDemo(UserRole role);
  Future<void> registerCustomer({
    required String fullName,
    required String email,
    required String password,
  });
  Future<void> resendVerificationEmail(String email);
  Future<void> sendPasswordReset(String email);
  Future<void> completePasswordReset(String newPassword);
  Future<void> signOut();
}

class HybridAuthRepository implements AuthRepository {
  static const String _demoSessionKey = 'smart_canteen_demo_profile_v1';

  @override
  Future<AppUserProfile?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedDemo = prefs.getString(_demoSessionKey);
    if (cachedDemo != null) {
      return AppUserProfile.fromJson(
        jsonDecode(cachedDemo) as Map<String, dynamic>,
      );
    }

    if (AppEnv.isDemoMode) return null;

    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null) return null;

    final data = await client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (data == null) return null;
    return AppUserProfile.fromJson(data);
  }

  @override
  Future<AppUserProfile> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (AppEnv.isDemoMode) {
      if (email.contains('vendor')) return signInDemo(UserRole.vendor);
      if (email.contains('admin')) return signInDemo(UserRole.administrator);
      return signInDemo(UserRole.customer);
    }

    final client = Supabase.instance.client;
    final response = await client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    final user = response.user;
    if (user == null) {
      throw const AuthException('Gagal masuk. Periksa email dan kata sandi.');
    }

    final profileRow = await client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .single();

    return AppUserProfile.fromJson(profileRow);
  }

  @override
  Future<AppUserProfile> signInDemo(UserRole role) async {
    final profile = switch (role) {
      UserRole.customer => DemoSeedData.demoCustomer,
      UserRole.vendor => DemoSeedData.demoVendor,
      UserRole.administrator => DemoSeedData.demoAdmin,
    };
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_demoSessionKey, jsonEncode(profile.toJson()));
    return profile;
  }

  @override
  Future<void> registerCustomer({
    required String fullName,
    required String email,
    required String password,
  }) async {
    if (AppEnv.isDemoMode) {
      await signInDemo(UserRole.customer);
      return;
    }

    await Supabase.instance.client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {'full_name': fullName.trim()},
    );
  }

  @override
  Future<void> resendVerificationEmail(String email) async {
    if (AppEnv.isDemoMode) return;
    await Supabase.instance.client.auth.resend(
      type: OtpType.signup,
      email: email.trim(),
    );
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    if (AppEnv.isDemoMode) return;
    await Supabase.instance.client.auth.resetPasswordForEmail(email.trim());
  }

  @override
  Future<void> completePasswordReset(String newPassword) async {
    if (AppEnv.isDemoMode) return;
    await Supabase.instance.client.auth.updateUser(
      UserAttributes(password: newPassword),
    );
  }

  @override
  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_demoSessionKey);
    if (!AppEnv.isDemoMode) {
      await Supabase.instance.client.auth.signOut();
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => HybridAuthRepository(),
);

class SessionController extends AsyncNotifier<AppUserProfile?> {
  @override
  Future<AppUserProfile?> build() async {
    return ref.read(authRepositoryProvider).restoreSession();
  }

  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(authRepositoryProvider)
          .signInWithEmail(email: email, password: password),
    );
  }

  Future<void> loginDemo(UserRole role) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).signInDemo(role),
    );
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).signOut();
    state = const AsyncData(null);
  }
}

final sessionProvider =
    AsyncNotifierProvider<SessionController, AppUserProfile?>(
      SessionController.new,
    );
