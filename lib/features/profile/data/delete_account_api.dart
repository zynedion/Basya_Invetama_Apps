import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../auth/domain/auth_session.dart';

class DeleteAccountFailure implements Exception {
  const DeleteAccountFailure(this.message, {this.uncertain = false});
  final String message;
  final bool uncertain;
}

class DeleteAccountApi {
  DeleteAccountApi({http.Client? client}) : _client = client;
  final http.Client? _client;
  Future<void> delete(
    AuthSession session,
    String password,
    bool personalData,
  ) async {
    final current = await session.recovery?.resolve() ?? session;
    final client = _client ?? http.Client();
    try {
      final response = await client
          .delete(
            Uri.parse('https://api.basyainvestama.id/app/profile/account'),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': current.authorizationHeader,
            },
            body: jsonEncode({
              'current_password': password,
              'confirmation': personalData ? 'Y' : 'N',
            }),
          )
          .timeout(const Duration(seconds: 30));
      if (response.statusCode >= 500 || response.statusCode == 408) {
        throw const FormatException();
      }
      dynamic body;
      try {
        body = jsonDecode(response.body);
      } catch (_) {
        if (response.statusCode >= 400 && response.statusCode < 500) {
          throw const DeleteAccountFailure(
            'Permintaan ditolak. Periksa kata sandi atau coba kembali nanti.',
          );
        }
        rethrow;
      }
      if (response.statusCode >= 400 && response.statusCode < 500) {
        throw DeleteAccountFailure(
          body is Map && body['message'] is String
              ? body['message'] as String
              : 'Akun belum dapat dihapus.',
        );
      }
      if (response.statusCode != 200 ||
          body is! Map ||
          body['status'] != true ||
          body['data'] is! Map ||
          body['data']['account_status'] != 'deleted' ||
          body['data']['session_invalidated'] != true) {
        throw const FormatException();
      }
    } on DeleteAccountFailure {
      rethrow;
    } catch (_) {
      throw const DeleteAccountFailure(
        'Hasil penghapusan belum dapat dipastikan. Jangan kirim ulang. Hubungi bantuan Basya untuk memeriksa akun Anda.',
        uncertain: true,
      );
    } finally {
      if (_client == null) client.close();
    }
  }
}
