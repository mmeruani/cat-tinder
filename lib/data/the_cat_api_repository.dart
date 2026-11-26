import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/breed.dart';
import '../models/cat.dart';
import 'cat_repository.dart';

class TheCatApiRepository implements CatRepository {
  TheCatApiRepository({
    required String baseUrl,
    required String apiKey,
    http.Client? client,
    this.timeout = const Duration(seconds: 12),
  }) : _baseUri = Uri.parse(baseUrl),
       _apiKey = apiKey,
       _client = client ?? http.Client();

  final Uri _baseUri;
  final String _apiKey;
  final http.Client _client;
  final Duration timeout;

  @override
  Future<Cat> fetchRandomCat() async {
    final data = await _getList('images/search', {'has_breeds': '1'});
    if (data.isEmpty || data.first is! Map<String, dynamic>) {
      throw const CatRepositoryException('Сервер не вернул кота');
    }
    try {
      return Cat.fromJson(data.first as Map<String, dynamic>);
    } on FormatException {
      throw const CatRepositoryException('Данные кота оказались неполными');
    }
  }

  @override
  Future<List<Breed>> fetchBreeds() async {
    final data = await _getList('breeds');
    if (data.isEmpty) {
      throw const CatRepositoryException('Каталог пород пока пуст');
    }
    try {
      return data
          .map((item) => Breed.fromJson(item as Map<String, dynamic>))
          .toList(growable: false);
    } on Object {
      throw const CatRepositoryException('Не удалось прочитать каталог пород');
    }
  }

  Future<List<dynamic>> _getList(
    String path, [
    Map<String, String>? query,
  ]) async {
    if (_apiKey.trim().isEmpty) {
      throw const CatRepositoryException(
        'API-ключ не задан. Добавьте CAT_API_KEY в конфигурацию запуска',
      );
    }
    final basePath = _baseUri.path.endsWith('/')
        ? _baseUri.path
        : '${_baseUri.path}/';
    final uri = _baseUri.replace(
      path: '$basePath$path',
      queryParameters: query,
    );
    try {
      final response = await _client
          .get(uri, headers: {'x-api-key': _apiKey})
          .timeout(timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final message = response.statusCode == 401 || response.statusCode == 403
            ? 'API-ключ не принят сервером'
            : 'Сервер временно недоступен (${response.statusCode})';
        throw CatRepositoryException(message);
      }
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! List) {
        throw const CatRepositoryException('Сервер вернул неожиданный ответ');
      }
      return decoded;
    } on CatRepositoryException {
      rethrow;
    } on TimeoutException {
      throw const CatRepositoryException('Сервер отвечает слишком долго');
    } on SocketException {
      throw const CatRepositoryException('Нет подключения к интернету');
    } on FormatException {
      throw const CatRepositoryException('Сервер вернул поврежденные данные');
    } on http.ClientException {
      throw const CatRepositoryException('Не удалось подключиться к серверу');
    }
  }

  @override
  void dispose() => _client.close();
}
