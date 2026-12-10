import 'dart:convert';
import 'package:http/http.dart' as http;

class RegistrationOptionsApi {
  RegistrationOptionsApi({http.Client? client}) : _client = client;
  final http.Client? _client;
  Map<String, dynamic>? _cached;
  Future<Map<String, dynamic>>? _pending;

  Future<Map<String, dynamic>> load() {
    if (_cached != null) return Future.value(_cached!);
    return _pending ??= _fetch().whenComplete(() => _pending = null);
  }

  Future<Map<String, dynamic>> _fetch() async {
    final client = _client ?? http.Client();
    try {
      final response = await client
          .get(
            Uri.parse('https://api.basyainvestama.id/app/register/options'),
            headers: {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 20));
      final body = jsonDecode(response.body);
      if (response.statusCode != 200 ||
          body is! Map ||
          body['status'] != true ||
          body['data'] is! Map) {
        throw const FormatException('Opsi pendaftaran tidak valid.');
      }
      final data = Map<String, dynamic>.from(body['data'] as Map);
      for (final key in [
        'banks',
        'marital_statuses',
        'professions',
        'employee_statuses',
      ]) {
        final items = data[key];
        if (items is! List ||
            items.isEmpty ||
            items.any(
              (e) => e is! Map || e['id'] is! int || e['name'] is! String,
            )) {
          throw const FormatException('Pilihan pendaftaran tidak lengkap.');
        }
      }
      _cached = data;
      return data;
    } finally {
      if (_client == null) client.close();
    }
  }
}

Uri? registrationLink(dynamic value) {
  final uri = Uri.tryParse(value is String ? value : '');
  return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty
      ? uri
      : null;
}
