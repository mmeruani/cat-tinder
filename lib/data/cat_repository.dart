import '../models/breed.dart';
import '../models/cat.dart';

abstract interface class CatRepository {
  Future<Cat> fetchRandomCat();
  Future<List<Breed>> fetchBreeds();
  void dispose();
}

class CatRepositoryException implements Exception {
  const CatRepositoryException(this.message);
  final String message;

  @override
  String toString() => message;
}
