import 'dart:async';

import 'package:cat_tinder/controllers/app_controller.dart';
import 'package:cat_tinder/data/cat_repository.dart';
import 'package:cat_tinder/models/breed.dart';
import 'package:cat_tinder/models/cat.dart';
import 'package:flutter_test/flutter_test.dart';

const testBreed = Breed(
  id: 'abys',
  name: 'Abyssinian',
  description: 'Description',
  temperament: 'Active',
  origin: 'Egypt',
  lifeSpan: '12 - 15',
  intelligence: 5,
);

class DelayedRepository implements CatRepository {
  final requests = <Completer<Cat>>[];

  @override
  Future<Cat> fetchRandomCat() {
    final completer = Completer<Cat>();
    requests.add(completer);
    return completer.future;
  }

  @override
  Future<List<Breed>> fetchBreeds() async => const [testBreed];

  @override
  void dispose() {}
}

class LateCompletingRepository implements CatRepository {
  final catCompleter = Completer<Cat>();
  final breedsCompleter = Completer<List<Breed>>();

  @override
  Future<Cat> fetchRandomCat() => catCompleter.future;

  @override
  Future<List<Breed>> fetchBreeds() => breedsCompleter.future;

  @override
  void dispose() {}
}

void main() {
  test('rapid reactions start only one request and count one like', () async {
    final repository = DelayedRepository();
    final controller = AppController(
      repository,
      reactionCooldown: Duration.zero,
    );

    final initialLoad = controller.loadCat();
    repository.requests.single.complete(
      const Cat(
        id: 'first',
        imageUrl: 'https://example.com/1.jpg',
        breed: testBreed,
      ),
    );
    await initialLoad;

    final firstReaction = controller.react(liked: true);
    final secondReaction = controller.react(liked: true);

    expect(controller.likeCount, 1);
    expect(repository.requests, hasLength(2));

    repository.requests.last.complete(
      const Cat(
        id: 'second',
        imageUrl: 'https://example.com/2.jpg',
        breed: testBreed,
      ),
    );
    await Future.wait([firstReaction, secondReaction]);
    expect(controller.currentCat?.id, 'second');
    await Future<void>.delayed(Duration.zero);
    controller.dispose();
  });

  test('requests completing after dispose do not mutate or notify', () async {
    final repository = LateCompletingRepository();
    final controller = AppController(repository);
    var notifications = 0;
    controller.addListener(() => notifications++);

    final catLoad = controller.loadCat();
    final breedsLoad = controller.loadBreeds();
    expect(notifications, 2);
    controller.dispose();

    repository.catCompleter.complete(
      const Cat(
        id: 'late-cat',
        imageUrl: 'https://example.com/late.jpg',
        breed: testBreed,
      ),
    );
    repository.breedsCompleter.complete(const [testBreed]);
    await Future.wait([catLoad, breedsLoad]);

    expect(controller.currentCat, isNull);
    expect(controller.breeds, isEmpty);
    expect(controller.catStatus, LoadStatus.loading);
    expect(controller.breedsStatus, LoadStatus.loading);
    expect(notifications, 2);
  });
}
