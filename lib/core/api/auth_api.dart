import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../utils/logger.dart';
import '../services/firebase_notification_service.dart';

final authApiProvider = Provider<AuthApi>(
  (ref) => AuthApi(Supabase.instance.client),
);

class AuthApi {
  final SupabaseClient _supabase;

  AuthApi(this._supabase);

  static String? validateEmail(String email) {
    if (email.isEmpty) return 'Email is required';
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) return 'Invalid email address';
    return null;
  }

  static String formatEmail(String email) => email.trim().toLowerCase();

  Future<Map<String, dynamic>> sendOtp(String email) async {
    try {
      AppLogger.i('Action: sendOtp - email: $email');
      await _supabase.auth.signInWithOtp(email: email);
      AppLogger.i('OTP sent successfully to $email');
      return {'success': true};
    } catch (e, st) {
      AppLogger.e('sendOtp error: $e', e, st);
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> verifyOtp(String email, String otp) async {
    try {
      AppLogger.i('Action: verifyOtp - email: $email');
      final response = await _supabase.auth.verifyOTP(
        email: email,
        token: otp,
        type: OtpType.signup,
      );
      if (response.session != null) {
        AppLogger.i('OTP verified successfully for $email');
        return {'success': true, 'token': response.session!.accessToken};
      }
      AppLogger.w('OTP verification failed for $email: session is null');
      return {'success': false, 'message': 'Verification failed'};
    } catch (e, st) {
      AppLogger.e('verifyOtp error: $e', e, st);
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> signInWithGoogle() async {
    try {
      AppLogger.i('Action: signInWithGoogle');

      try {
        final googleUser = await GoogleSignIn.instance.authenticate();
        final googleAuth = googleUser.authentication;

        if (googleAuth.idToken == null) {
          AppLogger.w('Google sign-in failed: no idToken');
          return {'success': false, 'message': 'Failed to get Google auth token'};
        }

        final response = await _supabase.auth.signInWithIdToken(
          provider: OAuthProvider.google,
          idToken: googleAuth.idToken!,
        );

        if (response.session != null) {
          AppLogger.i('Google sign-in successful');
          await FirebaseNotificationService.updateToken();
          return {'success': true};
        }

        return {'success': false, 'message': 'Authentication failed'};
      } on GoogleSignInException catch (e) {
        if (e.code == GoogleSignInExceptionCode.canceled) {
          AppLogger.w('Google sign-in cancelled by user');
          return {'success': false, 'message': 'Google sign-in cancelled'};
        }
        AppLogger.w('Google native sign-in failed: ${e.code}: ${e.description}');
        await _supabase.auth.signInWithOAuth(OAuthProvider.google);
        return {'success': true};
      } catch (e) {
        AppLogger.w('Google native sign-in failed, falling back to OAuth: $e');
        await _supabase.auth.signInWithOAuth(OAuthProvider.google);
        return {'success': true};
      }
    } catch (e, st) {
      AppLogger.e('signInWithGoogle error: $e', e, st);
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<void> signInWithApple() async {
    AppLogger.i('Action: signInWithApple');
    await _supabase.auth.signInWithOAuth(OAuthProvider.apple);
  }

  Future<Map<String, dynamic>> registerUser(
    String email,
    String name,
    String role,
  ) async {
    try {
      AppLogger.i('Action: registerUser - email: $email, name: $name, role: $role');
      final user = _supabase.auth.currentUser;
      if (user == null) {
        AppLogger.w('registerUser failed: No authenticated user');
        return {'success': false, 'message': 'No authenticated user'};
      }

      // Update profile in public.profiles
      final profileData = {
        'id': user.id,
        'name': name,
        'updated_at': DateTime.now().toIso8601String(),
      };
      AppLogger.d('Upserting profile: $profileData');
      await _supabase.from('profiles').upsert(profileData);

      // We can also store role in user metadata
      AppLogger.d('Updating user attributes with role: $role');
      await _supabase.auth.updateUser(UserAttributes(data: {'role': role}));

      AppLogger.i('User registration completed successfully for ${user.id}');
      return {
        'success': true,
        'user': {'id': user.id, 'email': email, 'name': name, 'role': role},
      };
    } catch (e, st) {
      AppLogger.e('registerUser error: $e', e, st);
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<void> signOut() async {
    AppLogger.i('Action: signOut');
    await _supabase.auth.signOut();
  }

  User? get currentUser => _supabase.auth.currentUser;

  String? getUserRole() {
    return _supabase.auth.currentUser?.userMetadata?['role'];
  }

  Future<bool> hasProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return false;
    try {
      AppLogger.i('Action: hasProfile check for user ${user.id}');
      final response = await _supabase
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();
      final exists = response != null;
      AppLogger.d('hasProfile result: $exists');
      return exists;
    } catch (e, st) {
      AppLogger.e('hasProfile error: $e', e, st);
      return false;
    }
  }

  Future<Map<String, dynamic>> signInWithEmailPassword(
    String email,
    String password,
  ) async {
    try {
      AppLogger.i('Action: signInWithEmailPassword - email: $email');
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      AppLogger.i('Sign in successful for $email (User ID: ${response.user?.id})');
      await FirebaseNotificationService.updateToken();
      return {'success': true, 'user': response.user};
    } catch (e, st) {
      AppLogger.e('signInWithEmailPassword error: $e', e, st);
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> signUpWithEmailPassword(
    String email,
    String password,
  ) async {
    try {
      AppLogger.i('Action: signUpWithEmailPassword - email: $email');
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
      );

      if (response.user != null) {
        AppLogger.i('Sign up successful, creating profile for ${response.user!.id}');
        // Create initial profile record if it doesn't exist
        await _supabase.from('profiles').upsert({
          'id': response.user!.id,
          'email': email,
          'role': 'customer', // Default role
          'created_at': DateTime.now().toIso8601String(),
        });
        await FirebaseNotificationService.updateToken();
      }

      return {'success': true, 'user': response.user};
    } catch (e, st) {
      AppLogger.e('signUpWithEmailPassword error: $e', e, st);
      return {'success': false, 'message': e.toString()};
    }
  }
}
