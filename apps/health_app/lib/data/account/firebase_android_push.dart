import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/account/account_models.dart';
import 'http_account_gateway.dart';

class FirebaseAndroidPush implements AccountAndroidPush {
  FirebaseAndroidPush(this.endpoint, this.preferences);

  final Uri endpoint;
  final SharedPreferencesAsync preferences;
  static const _enabledKey = 'android_push_enabled';
  ({String session, String? token})? _registered;
  Future<void> _pending = Future.value();

  Future<FirebaseMessaging> _messaging() async {
    try {
      await Firebase.initializeApp();
      return FirebaseMessaging.instance;
    } catch (_) {
      throw const AccountFailure('push_unavailable');
    }
  }

  @override
  Stream<void> get testMessages => FirebaseMessaging.onMessage
      .where((message) => message.data['kind'] == 'orange_of_health_push_test')
      .map<void>((_) {});

  @override
  Future<void> synchronize(AccountSession session) => _sync(session);

  Future<void> _sync(AccountSession session, {bool requestPermission = false}) {
    final next = _pending.then((_) async {
      if (!requestPermission &&
          await preferences.getBool(_enabledKey) != true) {
        return;
      }
      final messaging = await _messaging();
      final permission = requestPermission
          ? await messaging.requestPermission()
          : await messaging.getNotificationSettings();
      final allowed =
          permission.authorizationStatus == AuthorizationStatus.authorized;
      final token = allowed ? await messaging.getToken() : null;
      if (allowed && (token == null || token.isEmpty)) {
        throw const AccountFailure('push_unavailable');
      }
      final binding = (session: session.sessionId, token: token);
      if (_registered != binding || requestPermission) {
        await _withGateway(session, (api) => api.registerAndroidPush(token));
        _registered = binding;
      }
      if (!requestPermission) return;
      if (!allowed) throw const AccountFailure('push_permission');
      await preferences.setBool(_enabledKey, true);
    });
    _pending = next.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return next;
  }

  @override
  Future<void> sendTest(AccountSession session, String language) async {
    await _sync(session, requestPermission: true);
    try {
      await _withGateway(session, (api) => api.sendAndroidPushTest(language));
    } on AccountFailure catch (error) {
      if (error.code == 'push_not_registered') {
        _registered = null;
        final messaging = await _messaging();
        await messaging.deleteToken();
      }
      rethrow;
    }
  }

  Future<void> _withGateway(
    AccountSession session,
    Future<void> Function(HttpAccountGateway) work,
  ) async {
    final api = HttpAccountGateway(endpoint, token: session.token);
    try {
      await work(api);
    } finally {
      api.close();
    }
  }
}
