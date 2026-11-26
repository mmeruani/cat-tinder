import 'package:cat_tinder/data/cat_repository.dart';
import 'package:cat_tinder/data/the_cat_api_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('repository parses a cat and sends API key', () async {
    final client = MockClient((request) async {
      expect(
        request.url.toString(),
        'https://example.com/v1/images/search?has_breeds=1',
      );
      expect(request.headers['x-api-key'], 'test-key');
      return http.Response(
        '[{"id":"cat-1","url":"https://img.example/cat.jpg","breeds":[{"id":"beng","name":"Bengal","description":"Friendly","temperament":"Active","origin":"USA","life_span":"12 - 15","intelligence":5}]}]',
        200,
      );
    });
    final repository = TheCatApiRepository(
      baseUrl: 'https://example.com/v1',
      apiKey: 'test-key',
      client: client,
    );

    final cat = await repository.fetchRandomCat();
    expect(cat.id, 'cat-1');
    expect(cat.breed.name, 'Bengal');
    repository.dispose();
  });

  test('repository reports empty and unauthorized responses safely', () async {
    final emptyRepository = TheCatApiRepository(
      baseUrl: 'https://example.com/v1',
      apiKey: 'test-key',
      client: MockClient((_) async => http.Response('[]', 200)),
    );
    await expectLater(
      emptyRepository.fetchRandomCat(),
      throwsA(
        isA<CatRepositoryException>().having(
          (error) => error.message,
          'message',
          'Сервер не вернул кота',
        ),
      ),
    );

    final unauthorizedRepository = TheCatApiRepository(
      baseUrl: 'https://example.com/v1',
      apiKey: 'wrong',
      client: MockClient((_) async => http.Response('{}', 401)),
    );
    await expectLater(
      unauthorizedRepository.fetchBreeds(),
      throwsA(
        isA<CatRepositoryException>().having(
          (error) => error.message,
          'message',
          'API-ключ не принят сервером',
        ),
      ),
    );
  });
}
