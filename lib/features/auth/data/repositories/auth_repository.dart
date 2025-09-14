import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/models/user.dart' as app_user;
import '../../../../core/config/supabase_config.dart';

class AuthRepository {
  final SupabaseClient _supabase = Supabase.instance.client;
  final _uuid = const Uuid();
  
  Future<app_user.User?> getCurrentUser() async {
    try {
      final session = _supabase.auth.currentSession;
      if (session?.user == null) return null;

      final response = await _supabase
          .from(SupabaseConfig.usersTable)
          .select()
          .eq('id', session!.user.id)
          .single();

      return app_user.User.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  Future<app_user.User> signInWithEmail(String email, String password) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) {
        throw Exception('Failed to sign in');
      }

      // Get or create user profile
      app_user.User? user = await getCurrentUser();
      if (user == null) {
        user = await _createUserProfile(response.user!);
      } else {
        // Update last login
        await _supabase
            .from(SupabaseConfig.usersTable)
            .update({'last_login_at': DateTime.now().toIso8601String()})
            .eq('id', response.user!.id);
        
        user = user.copyWith(lastLoginAt: DateTime.now());
      }

      return user;
    } catch (e) {
      throw Exception('Sign in failed: ${e.toString()}');
    }
  }

  Future<app_user.User> signUpWithEmail(
    String email,
    String password, {
    String? name,
    String? phone,
  }) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
      );

      if (response.user == null) {
        throw Exception('Failed to create account');
      }

      // Create user profile
      final user = await _createUserProfile(
        response.user!,
        name: name,
        phone: phone,
      );

      return user;
    } catch (e) {
      throw Exception('Sign up failed: ${e.toString()}');
    }
  }

  Future<app_user.User> signInAnonymously() async {
    try {
      // Create anonymous user profile
      final anonymousId = _uuid.v4();
      final user = app_user.User(
        id: anonymousId,
        isAnonymous: true,
        createdAt: DateTime.now(),
      );

      await _supabase
          .from(SupabaseConfig.usersTable)
          .insert(user.toJson());

      return user;
    } catch (e) {
      throw Exception('Anonymous sign in failed: ${e.toString()}');
    }
  }

  Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();
    } catch (e) {
      throw Exception('Sign out failed: ${e.toString()}');
    }
  }

  Future<app_user.User> updateProfile(
    String userId, {
    String? name,
    String? phone,
  }) async {
    try {
      final updates = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (name != null) updates['name'] = name;
      if (phone != null) updates['phone'] = phone;

      await _supabase
          .from(SupabaseConfig.usersTable)
          .update(updates)
          .eq('id', userId);

      final response = await _supabase
          .from(SupabaseConfig.usersTable)
          .select()
          .eq('id', userId)
          .single();

      return app_user.User.fromJson(response);
    } catch (e) {
      throw Exception('Profile update failed: ${e.toString()}');
    }
  }

  Future<app_user.User> _createUserProfile(
    User user, {
    String? name,
    String? phone,
  }) async {
    final userProfile = app_user.User(
      id: user.id,
      name: name,
      email: user.email,
      phone: phone,
      createdAt: DateTime.now(),
      lastLoginAt: DateTime.now(),
      isAnonymous: false,
    );

    await _supabase
        .from(SupabaseConfig.usersTable)
        .insert(userProfile.toJson());

    return userProfile;
  }
}