import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:basya_investama/features/auth/data/member_registration_api.dart';
import 'package:basya_investama/features/forms/presentation/form_widgets.dart';

void main() {
  final photo = LocalAttachment(
    name: 'ktp.png',
    bytes: Uint8List.fromList([1, 2, 3]),
    isImage: true,
  );
  test(
    'public multipart submits separate family and partner and returns waiting KYC',
    () async {
      final api = MemberRegistrationApi(
        client: MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.path, '/app/register');
          expect(request.headers.containsKey('authorization'), isFalse);
          expect(
            request.headers['content-type'],
            contains('multipart/form-data'),
          );
          final body = request.body;
          expect(body, contains('name="family_name"'));
          expect(body, contains('Kerabat'));
          expect(body, contains('name="partner_name"'));
          expect(body, contains('Partner'));
          expect(body, contains('name="img_ktp"'));
          expect(body, contains('name="partner_img_ktp"'));
          return http.Response(
            jsonEncode({
              'status': true,
              'data': {
                'registration': {
                  'registration_id': 'N123',
                  'status': {'code': 'waiting_kyc'},
                },
                'next_action': 'wait_for_kyc_verification',
              },
            }),
            201,
          );
        }),
      );
      final result = await api.submit(
        {
          'is_join_come': 'Y',
          'family_name': 'Kerabat',
          'partner_name': 'Partner',
        },
        photo,
        photo,
      );
      expect(result['registration_id'], 'N123');
    },
  );

  for (final status in [422, 500, 408]) {
    test('HTTP $status is never replayed', () async {
      var count = 0;
      final api = MemberRegistrationApi(
        client: MockClient((request) async {
          count++;
          expect(request.body, isNot(contains('partner_img_ktp')));
          return http.Response(
            jsonEncode({
              'status': false,
              'errors': {'email': 'Email sudah terdaftar'},
            }),
            status,
          );
        }),
      );
      await expectLater(
        api.submit({'is_join_come': 'N'}, photo, photo),
        throwsA(
          isA<RegistrationFailure>().having(
            (e) => e.uncertain,
            'uncertain',
            status != 422,
          ),
        ),
      );
      expect(count, 1);
    });
  }
}
