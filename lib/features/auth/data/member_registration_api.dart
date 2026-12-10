import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../../forms/presentation/form_widgets.dart';

class RegistrationFailure implements Exception {
  const RegistrationFailure(this.message, {this.uncertain = false});
  final String message;
  final bool uncertain;
}

class MemberRegistrationApi {
  MemberRegistrationApi({http.Client? client}) : _client = client;
  final http.Client? _client;

  Future<Map<String, dynamic>> submit(
    Map<String, String> fields,
    LocalAttachment ktp,
    LocalAttachment? partnerKtp,
  ) async {
    final files = {
      'img_ktp': ktp,
      if (fields['is_join_come'] == 'Y') 'partner_img_ktp': partnerKtp,
    };
    final request =
        http.MultipartRequest(
            'POST',
            Uri.parse('https://api.basyainvestama.id/app/register'),
          )
          ..headers['Accept'] = 'application/json'
          ..fields.addAll(fields);
    for (final entry in files.entries) {
      final file = entry.value;
      final ext = file?.name.split('.').last.toLowerCase();
      if (file == null ||
          !['jpg', 'jpeg', 'png'].contains(ext) ||
          file.bytes.isEmpty ||
          file.bytes.length > 5 * 1024 * 1024) {
        throw const RegistrationFailure(
          'Foto KTP wajib JPG/JPEG/PNG, maksimal 5 MB.',
        );
      }
      request.files.add(
        http.MultipartFile.fromBytes(
          entry.key,
          file.bytes,
          filename: file.name,
          contentType: MediaType('image', ext == 'png' ? 'png' : 'jpeg'),
        ),
      );
    }
    final client = _client ?? http.Client();
    try {
      final response = await (() async => http.Response.fromStream(
        await client.send(request),
      ))().timeout(const Duration(seconds: 30));
      if (response.statusCode >= 500 || response.statusCode == 408) {
        throw const FormatException();
      }
      dynamic body;
      try {
        body = jsonDecode(response.body);
      } catch (_) {
        if (response.statusCode >= 400 && response.statusCode < 500) {
          throw const RegistrationFailure(
            'Pendaftaran ditolak server. Periksa data dan coba kembali.',
          );
        }
        rethrow;
      }
      if (response.statusCode >= 400 && response.statusCode < 500) {
        final errors = body is Map
            ? (body['errors'] ?? body['messages'])
            : null;
        final messages = errors is Map
            ? errors.values
                  .map((e) => e is List ? e.join(', ') : e.toString())
                  .join('\n')
            : null;
        throw RegistrationFailure(
          messages?.isNotEmpty == true
              ? messages!
              : (body is Map && body['message'] is String
                    ? body['message'] as String
                    : 'Pendaftaran belum dapat diproses.'),
        );
      }
      if (response.statusCode != 201 ||
          body is! Map ||
          body['status'] != true) {
        throw const FormatException();
      }
      final data = body['data'];
      final registration = data is Map ? data['registration'] : null;
      if (registration is! Map ||
          registration['registration_id'] is! String ||
          registration['status'] is! Map ||
          registration['status']['code'] != 'waiting_kyc' ||
          data['next_action'] != 'wait_for_kyc_verification') {
        throw const FormatException();
      }
      return Map<String, dynamic>.from(registration);
    } on RegistrationFailure {
      rethrow;
    } catch (_) {
      throw const RegistrationFailure(
        'Status pengiriman belum dapat dipastikan. Jangan kirim ulang; hubungi bantuan Basya untuk memeriksa pendaftaran Anda.',
        uncertain: true,
      );
    } finally {
      if (_client == null) client.close();
    }
  }
}
