import 'dart:async';

import 'package:flutter/material.dart';

import '../controllers/app_controller.dart';
import '../models/cat.dart';
import '../widgets/async_error_view.dart';
import '../widgets/network_image_view.dart';
import 'cat_details_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.controller});
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    if (controller.currentCat == null) {
      if (controller.catStatus == LoadStatus.error) {
        return AsyncErrorView(
          message: controller.catError ?? 'Не удалось загрузить кота',
          onRetry: controller.loadCat,
        );
      }
      return const Center(child: CircularProgressIndicator());
    }
    return _CatContent(controller: controller, cat: controller.currentCat!);
  }
}

class _CatContent extends StatefulWidget {
  const _CatContent({required this.controller, required this.cat});
  final AppController controller;
  final Cat cat;

  @override
  State<_CatContent> createState() => _CatContentState();
}

class _CatContentState extends State<_CatContent>
    with SingleTickerProviderStateMixin {
  static const _swipeThreshold = 60.0;
  late final AnimationController _motionController;
  Animation<double>? _motionAnimation;
  double _horizontalOffset = 0;
  bool _animating = false;

  @override
  void initState() {
    super.initState();
    _motionController =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 230),
        )..addListener(() {
          final animation = _motionAnimation;
          if (animation != null && mounted) {
            setState(() => _horizontalOffset = animation.value);
          }
        });
  }

  @override
  void dispose() {
    _motionController.dispose();
    super.dispose();
  }

  void _openDetails(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CatDetailsScreen(cat: widget.cat),
      ),
    );
  }

  Future<void> _animateOffset(double target, {required Curve curve}) async {
    _motionAnimation = Tween<double>(
      begin: _horizontalOffset,
      end: target,
    ).animate(CurvedAnimation(parent: _motionController, curve: curve));
    await _motionController.forward(from: 0);
  }

  Future<void> _returnToCenter() async {
    if (_animating || _horizontalOffset == 0) return;
    _animating = true;
    await _animateOffset(0, curve: Curves.easeOutBack);
    if (!mounted) return;
    setState(() => _animating = false);
  }

  Future<void> _commitReaction(bool liked) async {
    if (_animating || !widget.controller.canReact) return;
    _animating = true;
    final width = MediaQuery.sizeOf(context).width;
    await _animateOffset(
      (liked ? 1 : -1) * width * 1.35,
      curve: Curves.easeInCubic,
    );
    if (!mounted) return;
    await widget.controller.react(liked: liked);
    if (!mounted) return;
    _motionAnimation = null;
    _motionController.reset();
    setState(() {
      _horizontalOffset = 0;
      _animating = false;
    });
  }

  void _finishDrag() {
    if (_horizontalOffset.abs() >= _swipeThreshold) {
      unawaited(_commitReaction(_horizontalOffset > 0));
    } else {
      unawaited(_returnToCenter());
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final cat = widget.cat;
    final busy = controller.catStatus == LoadStatus.loading;
    final actionsEnabled = controller.canReact && !_animating;
    final dragProgress = (_horizontalOffset.abs() / _swipeThreshold).clamp(
      0.0,
      1.0,
    );
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 36),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Кототиндер',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    Semantics(
                      identifier: 'like_counter',
                      label: 'Лайков: ${controller.likeCount}',
                      child: Chip(
                        key: const Key('like_counter'),
                        avatar: const Icon(Icons.favorite, size: 18),
                        label: Text('${controller.likeCount}'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Semantics(
                  identifier: 'cat_card',
                  button: true,
                  label: 'Открыть информацию о породе ${cat.breed.name}',
                  child: GestureDetector(
                    key: const Key('cat_card'),
                    onTap: actionsEnabled ? () => _openDetails(context) : null,
                    onHorizontalDragStart: !actionsEnabled
                        ? null
                        : (_) {
                            _motionController.stop();
                            _motionAnimation = null;
                            setState(() => _horizontalOffset = 0);
                          },
                    onHorizontalDragUpdate: !actionsEnabled
                        ? null
                        : (details) {
                            setState(
                              () => _horizontalOffset +=
                                  details.primaryDelta ?? 0,
                            );
                          },
                    onHorizontalDragEnd: !actionsEnabled
                        ? null
                        : (_) => _finishDrag(),
                    onHorizontalDragCancel: !actionsEnabled
                        ? null
                        : () => unawaited(_returnToCenter()),
                    child: Transform.translate(
                      offset: Offset(_horizontalOffset, 0),
                      child: Transform.rotate(
                        angle: _horizontalOffset / 850,
                        child: Stack(
                          children: [
                            Card(
                              clipBehavior: Clip.antiAlias,
                              elevation: 5,
                              margin: EdgeInsets.zero,
                              child: Column(
                                children: [
                                  SizedBox(
                                    height: (constraints.maxHeight * 0.48)
                                        .clamp(220.0, 410.0),
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        NetworkImageView(
                                          key: ValueKey(cat.id),
                                          url: cat.imageUrl,
                                        ),
                                        if (busy)
                                          ColoredBox(
                                            color: Colors.black.withValues(
                                              alpha: 0.24,
                                            ),
                                            child: const Center(
                                              child: CircularProgressIndicator(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(18),
                                    child: Semantics(
                                      identifier: 'cat_breed_name',
                                      header: true,
                                      child: Text(
                                        cat.breed.name,
                                        key: const Key('cat_breed_name'),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (_horizontalOffset != 0)
                              Positioned(
                                top: 22,
                                left: _horizontalOffset < 0 ? 18 : null,
                                right: _horizontalOffset > 0 ? 18 : null,
                                child: Opacity(
                                  opacity: dragProgress,
                                  child: _SwipeBadge(
                                    liked: _horizontalOffset > 0,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (controller.catStatus == LoadStatus.error) ...[
                  const SizedBox(height: 10),
                  Text(
                    controller.catError ??
                        'Не удалось загрузить следующего кота',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  Semantics(
                    identifier: 'retry_button',
                    button: true,
                    child: TextButton.icon(
                      key: const Key('retry_button'),
                      onPressed: controller.loadCat,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Повторить'),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _ReactionButton(
                      identifier: 'dislike_button',
                      icon: Icons.close_rounded,
                      tooltip: 'Пропустить',
                      foreground: Theme.of(context).colorScheme.error,
                      onPressed: !actionsEnabled
                          ? null
                          : () => unawaited(_commitReaction(false)),
                    ),
                    const SizedBox(width: 28),
                    _ReactionButton(
                      identifier: 'like_button',
                      icon: Icons.favorite_rounded,
                      tooltip: 'Нравится',
                      foreground: const Color(0xFFE84275),
                      onPressed: !actionsEnabled
                          ? null
                          : () => unawaited(_commitReaction(true)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SwipeBadge extends StatelessWidget {
  const _SwipeBadge({required this.liked});

  final bool liked;

  @override
  Widget build(BuildContext context) {
    final color = liked ? const Color(0xFF169B62) : const Color(0xFFD13B4D);
    return Transform.rotate(
      angle: liked ? -0.12 : 0.12,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          border: Border.all(color: color, width: 3),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Text(
            liked ? 'НРАВИТСЯ' : 'ПРОПУСТИТЬ',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}

class _ReactionButton extends StatelessWidget {
  const _ReactionButton({
    required this.identifier,
    required this.icon,
    required this.tooltip,
    required this.foreground,
    required this.onPressed,
  });
  final String identifier;
  final IconData icon;
  final String tooltip;
  final Color foreground;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      identifier: identifier,
      button: true,
      child: IconButton.filledTonal(
        key: Key(identifier),
        onPressed: onPressed,
        tooltip: tooltip,
        icon: Icon(icon),
        color: foreground,
        iconSize: 34,
        padding: const EdgeInsets.all(18),
      ),
    );
  }
}
