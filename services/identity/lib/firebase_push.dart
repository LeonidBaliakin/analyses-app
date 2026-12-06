import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;

enum PushDelivery { accepted, unregistered, unavailable, uncertain }

typedef SendAndroidPush = Future<PushDelivery> Function(
  String token,
  String language,
);

class FirebasePush {
  FirebasePush.fromFile(String path) {
    try {
      final json = jsonDecode(File(path).readAsStringSync());
      final project = (json as Map<String, dynamic>)['project_id'];
      if (project is! String ||
          !RegExp(r'^[a-z0-9][a-z0-9-]+$').hasMatch(project)) {
        throw const FormatException();
      }
      _endpoint = Uri.https(
        'fcm.googleapis.com',
        '/v1/projects/$project/messages:send',
      );
      _credentials = ServiceAccountCredentials.fromJson(json);
    } catch (_) {
      throw StateError('Invalid Firebase service account configuration');
    }
  }

  late final Uri _endpoint;
  late final ServiceAccountCredentials _credentials;

  Future<PushDelivery> sendTest(String token, String language) async {
    final client = http.Client();
    var sending = false;
    try {
      return await (() async {
        final credentials = await obtainAccessCredentialsViaServiceAccount(
          _credentials,
          const ['https://www.googleapis.com/auth/firebase.messaging'],
          client,
        );
        sending = true;
        final response = await client.post(
          _endpoint,
          headers: {
            'authorization': 'Bearer ${credentials.accessToken.data}',
            'content-type': 'application/json',
          },
          body: jsonEncode({
            'message': {
              'token': token,
              'notification': {
                'title': 'Orange of Health',
                'body': language == 'ru'
                    ? 'Тестовое уведомление получено.'
                    : 'Test notification received.',
              },
              'data': {'kind': 'orange_of_health_push_test'},
              'android': {'ttl': '60s'},
            },
          }),
        );
        if (response.statusCode == 200) return PushDelivery.accepted;
        if (response.statusCode == 404) {
          final error = (jsonDecode(response.body) as Map)['error'];
          final details = error is Map ? error['details'] : null;
          if (details is List &&
              details.any(
                (entry) => entry is Map && entry['errorCode'] == 'UNREGISTERED',
              )) {
            return PushDelivery.unregistered;
          }
        }
        return response.statusCode >= 500
            ? PushDelivery.uncertain
            : PushDelivery.unavailable;
      })().timeout(const Duration(seconds: 12));
    } catch (_) {
      return sending ? PushDelivery.uncertain : PushDelivery.unavailable;
    } finally {
      client.close();
    }
  }
}
