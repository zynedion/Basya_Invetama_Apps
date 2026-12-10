import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:basya_investama/features/auth/data/registration_options_api.dart';
import 'package:basya_investama/features/auth/presentation/member_registration_page.dart';
import 'package:basya_investama/features/forms/presentation/form_widgets.dart';

void main() {
  Map<String, dynamic> fixture() => {
    for (final key in [
      'banks',
      'professions',
      'employee_statuses',
      'marital_statuses',
    ])
      key: [
        {'id': 42, 'name': 'Pilihan dari API'},
      ],
  };

  test('options is public, shared in flight and cached', () async {
    var calls = 0;
    final api = RegistrationOptionsApi(
      client: MockClient((request) async {
        calls++;
        expect(request.url.path, '/app/register/options');
        expect(request.method, 'GET');
        expect(request.headers.containsKey('authorization'), isFalse);
        return http.Response(
          jsonEncode({'status': true, 'data': fixture()}),
          200,
        );
      }),
    );
    await Future.wait([api.load(), api.load()]);
    final data = await api.load();
    expect(data['banks'][0]['id'], 42);
    expect(calls, 1);
  });

  testWidgets('partner is conditional; email and KTP are required', (
    tester,
  ) async {
    final api = RegistrationOptionsApi(
      client: MockClient(
        (_) async =>
            http.Response(jsonEncode({'status': true, 'data': fixture()}), 200),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(home: MemberRegistrationPage(optionsApi: api)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Data pribadi partner'), findsNothing);
    final email = tester.widget<TextFormField>(
      find.byKey(const ValueKey('member:Email')),
    );
    expect(email.validator!(''), isNotNull);
    expect(
      tester
          .widget<BasyaAttachmentField>(find.byType(BasyaAttachmentField))
          .required,
      isTrue,
    );
    final toggle = find.byType(SwitchListTile);
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(find.text('Data pribadi partner'), findsOneWidget);
    expect(find.text('Rekening bank partner'), findsNothing);
    expect(find.byKey(const ValueKey('partner:Nama lengkap')), findsOneWidget);
    expect(find.byKey(const ValueKey('partner:Nomor HP')), findsOneWidget);
    expect(find.byKey(const ValueKey('partner:Alamat')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('member:Nama lengkap kerabat')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('member:Nomor HP kerabat')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('member:Alamat kerabat')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('partner:marital_statuses')),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('partner:banks')), findsNothing);
    expect(find.byKey(const ValueKey('partner:Nomor rekening')), findsNothing);
    expect(
      find.byKey(const ValueKey('partner:Nama pemilik rekening')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('member:marital_statuses')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('member:banks')), findsOneWidget);
    expect(find.text('Informasi pekerjaan partner'), findsOneWidget);
    expect(find.byType(BasyaAttachmentField), findsNWidgets(2));
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(find.text('Data pribadi partner'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
