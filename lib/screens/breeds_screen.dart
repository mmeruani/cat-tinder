import 'package:flutter/material.dart';

import '../controllers/app_controller.dart';
import '../models/breed.dart';
import '../widgets/async_error_view.dart';
import '../widgets/network_image_view.dart';
import 'breed_details_screen.dart';

class BreedsScreen extends StatelessWidget {
  const BreedsScreen({super.key, required this.controller});
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    if (controller.breeds.isEmpty) {
      if (controller.breedsStatus == LoadStatus.error) {
        return AsyncErrorView(
          message: controller.breedsError ?? 'Не удалось загрузить каталог',
          onRetry: controller.loadBreeds,
        );
      }
      return const Center(child: CircularProgressIndicator());
    }
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            sliver: SliverToBoxAdapter(
              child: Text(
                'Породы кошек',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
            sliver: SliverList.builder(
              itemCount: controller.breeds.length,
              itemBuilder: (context, index) => _BreedTile(
                breed: controller.breeds[index],
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        BreedDetailsScreen(breed: controller.breeds[index]),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BreedTile extends StatelessWidget {
  const _BreedTile({required this.breed, required this.onTap});
  final Breed breed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.all(10),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox.square(
            dimension: 58,
            child: breed.imageUrl == null
                ? const ColoredBox(
                    color: Color(0xFFFFE1E8),
                    child: Icon(Icons.pets_rounded),
                  )
                : NetworkImageView(url: breed.imageUrl!),
          ),
        ),
        title: Text(breed.name, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(breed.origin),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}
