import 'breed.dart';

class Cat {
  const Cat({required this.id, required this.imageUrl, required this.breed});

  final String id;
  final String imageUrl;
  final Breed breed;

  factory Cat.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final url = json['url'];
    final breeds = json['breeds'];
    if (id is! String || id.isEmpty || url is! String || url.isEmpty) {
      throw const FormatException('Invalid cat data');
    }
    if (breeds is! List ||
        breeds.isEmpty ||
        breeds.first is! Map<String, dynamic>) {
      throw const FormatException('Cat has no breed');
    }
    return Cat(
      id: id,
      imageUrl: url,
      breed: Breed.fromJson(breeds.first as Map<String, dynamic>),
    );
  }
}
