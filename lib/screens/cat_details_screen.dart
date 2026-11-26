import 'package:flutter/material.dart';

import '../models/cat.dart';
import '../widgets/network_image_view.dart';

class CatDetailsScreen extends StatelessWidget {
  const CatDetailsScreen({super.key, required this.cat});
  final Cat cat;

  @override
  Widget build(BuildContext context) {
    final breed = cat.breed;
    return Scaffold(
      appBar: AppBar(title: Text(breed.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SizedBox(
              height: 300,
              child: NetworkImageView(url: cat.imageUrl),
            ),
          ),
          const SizedBox(height: 24),
          Text(breed.name, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 12),
          Text(breed.description, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 20),
          _InfoRow(icon: Icons.public, label: 'Страна', value: breed.origin),
          _InfoRow(
            icon: Icons.psychology_alt_outlined,
            label: 'Характер',
            value: breed.temperament,
          ),
          _InfoRow(
            icon: Icons.cake_outlined,
            label: 'Продолжительность жизни',
            value: '${breed.lifeSpan} лет',
          ),
          _InfoRow(
            icon: Icons.lightbulb_outline,
            label: 'Интеллект',
            value: breed.intelligence > 0
                ? '${breed.intelligence} из 5'
                : 'Не указан',
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 3),
                Text(value),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
