import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiConfigService {
  ApiConfigService._();

  static final ApiConfigService _instance = ApiConfigService._();
  static ApiConfigService get instance => _instance;

  static const _keyEndpoint = 'api_endpoint';
  static const _keyApiKey = 'api_key';
  static const _keyModel = 'api_model';

  final _storage = const FlutterSecureStorage();

  String? _cachedEndpoint;
  String? _cachedApiKey;
  String? _cachedModel;

  Future<String> get endpoint async {
    _cachedEndpoint ??=
        await _storage.read(key: _keyEndpoint) ?? 'https://api.deepseek.com';
    return _cachedEndpoint!;
  }

  Future<String> get apiKey async {
    _cachedApiKey ??= await _storage.read(key: _keyApiKey) ?? '';
    return _cachedApiKey!;
  }

  Future<String> get model async {
    _cachedModel ??=
        await _storage.read(key: _keyModel) ?? 'deepseek-chat';
    return _cachedModel!;
  }

  Future<bool> get isConfigured async => (await apiKey).isNotEmpty;

  Future<void> setEndpoint(String value) async {
    await _storage.write(key: _keyEndpoint, value: value);
    _cachedEndpoint = value;
  }

  Future<void> setApiKey(String value) async {
    await _storage.write(key: _keyApiKey, value: value);
    _cachedApiKey = value;
  }

  Future<void> setModel(String value) async {
    await _storage.write(key: _keyModel, value: value);
    _cachedModel = value;
  }
}
