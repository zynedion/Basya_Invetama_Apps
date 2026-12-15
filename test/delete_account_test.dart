import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:basya_investama/features/profile/data/delete_account_api.dart';
import 'package:basya_investama/features/auth/domain/auth_session.dart';

void main() {
  final session = AuthSession(
    accessToken: 'test',
    tokenType: 'Bearer',
    expiresAt: DateTime.utc(2030),
  );
  for (final value in [false, true]) {
    test('confirmation ${value ? 'Y' : 'N'} with exact password', () async {
      final api = DeleteAccountApi(
        client: MockClient((request) async {
          expect(request.method, 'DELETE');
          expect(request.url.path, '/app/profile/account');
          expect(request.headers['Authorization'], 'Bearer test');
          expect(jsonDecode(request.body), {
            'current_password': ' password ',
            'confirmation': value ? 'Y' : 'N',
          });
          return http.Response(
            jsonEncode({
              'status': true,
              'data': {
                'account_status': 'deleted',
                'session_invalidated': true,
              },
            }),
            200,
          );
        }),
      );
      await api.delete(session, ' password ', value);
    });
  }
  for (final status in [400, 401, 500, 408]) {
    test('HTTP $status never replays deletion', () async {
      var calls = 0;
      final api = DeleteAccountApi(
        client: MockClient((_) async {
          calls++;
          return http.Response('{"message":"Ditolak"}', status);
        }),
      );
      await expectLater(
        api.delete(session, 'password', false),
        throwsA(
          isA<DeleteAccountFailure>().having(
            (e) => e.uncertain,
            'uncertain',
            status >= 500 || status == 408,
          ),
        ),
      );
      expect(calls, 1);
    });
  }
}
