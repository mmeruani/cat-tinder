class Breed {
  const Breed({
    required this.id,
    required this.name,
    required this.description,
    required this.temperament,
    required this.origin,
    required this.lifeSpan,
    required this.intelligence,
    this.imageUrl,
  });

  final String id;
  final String name;
  final String description;
  final String temperament;
  final String origin;
  final String lifeSpan;
  final int intelligence;
  final String? imageUrl;

  factory Breed.fromJson(Map<String, dynamic> json) {
    final image = json['image'];
    return Breed(
      id: _requiredString(json, 'id'),
      name: _requiredString(json, 'name'),
      description: _string(
        json['description'],
        fallback: 'Описание отсутствует',
      ),
      temperament: _string(json['temperament'], fallback: 'Не указан'),
      origin: _string(json['origin'], fallback: 'Не указано'),
      lifeSpan: _string(json['life_span'], fallback: 'Не указана'),
      intelligence: json['intelligence'] is num
          ? (json['intelligence'] as num).toInt()
          : 0,
      imageUrl: image is Map<String, dynamic>
          ? _nullableString(image['url'])
          : null,
    );
  }

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = _nullableString(json[key]);
    if (value == null) {
      throw const FormatException('Missing required breed data');
    }
    return value;
  }

  static String _string(Object? value, {required String fallback}) =>
      _nullableString(value) ?? fallback;

  static String? _nullableString(Object? value) {
    if (value is! String || value.trim().isEmpty) return null;
    return value.trim();
  }
}
