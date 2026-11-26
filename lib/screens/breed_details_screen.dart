import 'package:flutter/material.dart';

import '../models/breed.dart';
import '../widgets/network_image_view.dart';

class BreedDetailsScreen extends StatelessWidget {
  const BreedDetailsScreen({super.key, required this.breed});
  final Breed breed;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(breed.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          if (breed.imageUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: SizedBox(
                height: 240,
                child: NetworkImageView(url: breed.imageUrl!),
              ),
            ),
          const SizedBox(height: 20),
          Text(breed.name, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 12),
          Text(breed.description, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 24),
          _Characteristic(title: 'Происхождение', value: breed.origin),
          _Characteristic(title: 'Характер', value: breed.temperament),
          _Characteristic(
            title: 'Продолжительность жизни',
            value: '${breed.lifeSpan} лет',
          ),
          _Characteristic(
            title: 'Интеллект',
            value: breed.intelligence > 0
                ? '${breed.intelligence} из 5'
                : 'Не указан',
          ),
        ],
      ),
    );
  }
}

class _Characteristic extends StatelessWidget {
  const _Characteristic({required this.title, required this.value});
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 5),
            Text(value),
          ],
        ),
      ),
    );
  }
}
