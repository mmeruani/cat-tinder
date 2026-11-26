import 'package:cat_tinder/app.dart';
import 'package:cat_tinder/data/cat_repository.dart';
import 'package:cat_tinder/models/breed.dart';
import 'package:cat_tinder/models/cat.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const breed = Breed(
  id: 'beng',
  name: 'Bengal',
  description: 'Активная и дружелюбная порода.',
  temperament: 'Умный, активный',
  origin: 'США',
  lifeSpan: '12 - 15',
  intelligence: 5,
);

Cat cat(String id) =>
    Cat(id: id, imageUrl: 'https://example.com/$id.jpg', breed: breed);

class FakeRepository implements CatRepository {
  FakeRepository({this.error});
  final CatRepositoryException? error;
  int catCalls = 0;

  @override
  Future<List<Breed>> fetchBreeds() async => const [breed];

  @override
  Future<Cat> fetchRandomCat() async {
    catCalls++;
    if (error != null) throw error!;
    return cat('cat-$catCalls');
  }

  @override
  void dispose() {}
}

void main() {
  testWidgets('like increments once and loads exactly one next cat', (
    tester,
  ) async {
    final repository = FakeRepository();
    await tester.pumpWidget(CatTinderApp(repository: repository));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('cat_breed_name')), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(repository.catCalls, 1);

    await tester.tap(find.byKey(const Key('like_button')));
    await tester.pumpAndSettle();

    expect(find.text('1'), findsOneWidget);
    expect(repository.catCalls, 2);
  });

  testWidgets('details keep current cat and likes after return', (
    tester,
  ) async {
    final repository = FakeRepository();
    await tester.pumpWidget(CatTinderApp(repository: repository));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('like_button')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.tap(find.byKey(const Key('cat_card')));
    await tester.pumpAndSettle();

    expect(find.text('Активная и дружелюбная порода.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
    expect(repository.catCalls, 2);
  });

  testWidgets('left swipe skips one cat without increasing likes', (
    tester,
  ) async {
    final repository = FakeRepository();
    await tester.pumpWidget(CatTinderApp(repository: repository));
    await tester.pumpAndSettle();

    await tester.fling(
      find.byKey(const Key('cat_card')),
      const Offset(-400, 0),
      1200,
    );
    await tester.pumpAndSettle();

    expect(find.text('0'), findsOneWidget);
    expect(repository.catCalls, 2);
  });

  testWidgets('right swipe likes once and loads exactly one next cat', (
    tester,
  ) async {
    final repository = FakeRepository();
    await tester.pumpWidget(CatTinderApp(repository: repository));
    await tester.pumpAndSettle();

    await tester.fling(
      find.byKey(const Key('cat_card')),
      const Offset(400, 0),
      1200,
    );
    await tester.pumpAndSettle();

    expect(find.text('1'), findsOneWidget);
    expect(repository.catCalls, 2);
  });

  testWidgets('slow drag reacts by distance and short drag is ignored', (
    tester,
  ) async {
    final repository = FakeRepository();
    await tester.pumpWidget(CatTinderApp(repository: repository));
    await tester.pumpAndSettle();

    final card = find.byKey(const Key('cat_card'));
    final cardVisual = find.byType(Card).first;
    final initialCenter = tester.getCenter(cardVisual);
    await tester.timedDrag(
      card,
      const Offset(25, 0),
      const Duration(seconds: 1),
    );
    await tester.pumpAndSettle();
    expect(repository.catCalls, 1);
    expect(find.text('0'), findsOneWidget);
    expect(tester.getCenter(cardVisual), initialCenter);

    await tester.timedDrag(
      card,
      const Offset(100, 0),
      const Duration(seconds: 1),
    );
    await tester.pumpAndSettle();
    expect(repository.catCalls, 2);
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('rapid taps react once until cooldown ends', (tester) async {
    final repository = FakeRepository();
    await tester.pumpWidget(CatTinderApp(repository: repository));
    await tester.pumpAndSettle();

    final likeButton = find.byKey(const Key('like_button'));
    await tester.tap(likeButton);
    await tester.pumpAndSettle();
    for (var index = 0; index < 7; index++) {
      await tester.tap(likeButton, warnIfMissed: false);
    }
    await tester.pump(const Duration(milliseconds: 50));

    expect(repository.catCalls, 2);
    expect(find.text('1'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 700));
    await tester.tap(likeButton);
    await tester.pumpAndSettle();
    expect(repository.catCalls, 3);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('error shows safe message and retry button', (tester) async {
    final repository = FakeRepository(
      error: const CatRepositoryException('Нет подключения к интернету'),
    );
    await tester.pumpWidget(CatTinderApp(repository: repository));
    await tester.pumpAndSettle();

    expect(find.text('Нет подключения к интернету'), findsOneWidget);
    expect(find.byKey(const Key('retry_button')), findsOneWidget);
  });

  testWidgets('breeds tab opens cached catalog and details', (tester) async {
    await tester.pumpWidget(CatTinderApp(repository: FakeRepository()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Породы'));
    await tester.pumpAndSettle();
    expect(find.text('Породы кошек'), findsOneWidget);
    await tester.tap(find.text('Bengal'));
    await tester.pumpAndSettle();
    expect(find.text('Происхождение'), findsOneWidget);
    expect(find.text('Интеллект'), findsOneWidget);
  });
}
