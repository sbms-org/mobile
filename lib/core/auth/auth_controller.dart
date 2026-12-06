import 'package:flutter/widgets.dart';

import '../services/secure_storage_service.dart';
import 'app_user.dart';
import 'auth_api.dart';

class AuthController extends ChangeNotifier {
  AuthController({AuthApi? api}) : _api = api ?? AuthApi.instance;

  final AuthApi _api;

  AppUser? _user;
  bool _initialising = true;
  bool _busy = false;
  String? _error;

  AppUser? get user => _user;
  bool get initialising => _initialising;
  bool get busy => _busy;
  String? get error => _error;
  bool get isSignedIn => _user != null;

  bool can(String permission) => _user?.can(permission) ?? false;

  Future<void> restore() async {
    final cached = await SecureStorageService.getUserData();
    final token = await SecureStorageService.getAccessToken();
    if (cached != null) {
      _user = AppUser.fromJson(cached);
    }
    if (token == null || token.isEmpty) {
      _initialising = false;
      notifyListeners();
      return;
    }
    try {
      final fresh = await _api.me();
      await _storeUser(fresh);
    } catch (error) {
      // Keep the cached profile so discovery and drafts remain usable while
      // the device is offline. The access token, if expired, is refreshed by
      // the API client on the next successful request.
      if (_user == null) {
        await SecureStorageService.clearSession();
      }
      debugPrint('Session restore failed: $error');
    } finally {
      _initialising = false;
      notifyListeners();
    }
  }

  Future<bool> login(String identifier, String password) async {
    return _run(() async {
      final fresh = await _api.login(identifier: identifier, password: password);
      await _storeUser(fresh);
    });
  }

  Future<Map<String, dynamic>?> register({
    required String accountType,
    required String fullName,
    required String password,
    String? phone,
    String? email,
    String? dateOfBirth,
  }) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final challenge = await _api.register(
        accountType: accountType,
        fullName: fullName,
        password: password,
        phone: phone,
        email: email,
        dateOfBirth: dateOfBirth,
      );
      return challenge;
    } catch (error) {
      _error = _message(error);
      return null;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<bool> verifyLoginOtp(String challengeId, String code) async {
    return _run(() async {
      final fresh = await _api.verifyLoginOtp(
        challengeId: challengeId,
        code: code,
      );
      await _storeUser(fresh);
    });
  }

  Future<bool> switchRole(String role) async {
    return _run(() async {
      final fresh = await _api.switchRole(role);
      await _storeUser(fresh);
    });
  }

  Future<bool> updateProfile({
    String? fullName,
    String? bio,
    String? city,
    String? locale,
  }) async {
    return _run(() async {
      await _api.updateProfile(
        fullName: fullName,
        bio: bio,
        city: city,
        locale: locale,
      );
      final fresh = await _api.me();
      await _storeUser(fresh);
    });
  }

  Future<void> logout() async {
    await _api.logout();
    _user = null;
    _error = null;
    notifyListeners();
  }

  Future<void> refreshMe() async {
    try {
      final fresh = await _api.me();
      await _storeUser(fresh);
    } catch (error) {
      debugPrint('Unable to refresh profile: $error');
    }
  }

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (error) {
      _error = _message(error);
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> _storeUser(AppUser fresh) async {
    _user = fresh;
    await SecureStorageService.saveUserData(fresh.toJson());
  }

  String _message(Object error) {
    if (error is AuthException) return error.message;
    final text = error.toString();
    return text
        .replaceFirst('ApiException: ', '')
        .replaceFirst('Exception: ', '');
  }
}

/// Exposes the single [AuthController] to the widget tree without a state
/// management dependency. Screens rebuild when the session changes.
class AuthScope extends InheritedNotifier<AuthController> {
  const AuthScope({
    super.key,
    required AuthController controller,
    required super.child,
  }) : super(notifier: controller);

  static AuthController of(BuildContext context, {bool listen = true}) {
    if (listen) {
      final scope = context.dependOnInheritedWidgetOfExactType<AuthScope>();
      assert(scope != null, 'AuthScope is missing above this widget');
      return scope!.notifier!;
    }
    final element = context.getElementForInheritedWidgetOfExactType<AuthScope>();
    final scope = element?.widget as AuthScope?;
    assert(scope != null, 'AuthScope is missing above this widget');
    return scope!.notifier!;
  }
}
