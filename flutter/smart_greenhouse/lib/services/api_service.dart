import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants.dart';
import '../models/greenhouse_state.dart';

class ApiService {
  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<GreenhouseState> fetchStatus() => _get('/api/status');

  Future<GreenhouseState> setPump(bool on) =>
      _get('/api/pump?state=${on ? 'on' : 'off'}');

  Future<GreenhouseState> setGrowLight(bool on) =>
      _get('/api/light?state=${on ? 'on' : 'off'}');

  Future<GreenhouseState> setMode(String mode) => _get('/api/mode?mode=$mode');

  Future<Map<String, dynamic>> fetchWifiStatus({String? baseUrl}) async {
    final base = baseUrl ?? AppConstants.baseUrl;
    final response = await _client
        .get(Uri.parse('$base/api/wifi/status'))
        .timeout(AppConstants.requestTimeout);
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<GreenhouseState> _get(String path) async {
    final uri = Uri.parse('${AppConstants.baseUrl}$path');
    final response =
        await _client.get(uri).timeout(AppConstants.requestTimeout);
    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (body['ok'] != true) {
      throw Exception('Unexpected response from Arduino');
    }
    return GreenhouseState.fromJson(body);
  }

  void dispose() => _client.close();
}
