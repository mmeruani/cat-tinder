import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/cat_repository.dart';
import '../models/breed.dart';
import '../models/cat.dart';

enum LoadStatus { initial, loading, ready, error }

class AppController extends ChangeNotifier {
  AppController(
    this._repository, {
    this.reactionCooldown = const Duration(milliseconds: 650),
  });

  final CatRepository _repository;
  final Duration reactionCooldown;
  Cat? currentCat;
  List<Breed> breeds = const [];
  int likeCount = 0;
  LoadStatus catStatus = LoadStatus.initial;
  LoadStatus breedsStatus = LoadStatus.initial;
  String? catError;
  String? breedsError;
  bool _disposed = false;
  bool _reactionLocked = false;
  Timer? _reactionTimer;

  bool get isChangingCat =>
      catStatus == LoadStatus.loading && currentCat != null;
  bool get canReact =>
      !_reactionLocked && catStatus == LoadStatus.ready && currentCat != null;

  Future<void> initialize() async {
    await Future.wait([loadCat(), loadBreeds()]);
  }

  Future<void> loadCat() async {
    if (catStatus == LoadStatus.loading) return;
    catStatus = LoadStatus.loading;
    catError = null;
    _notify();
    try {
      final cat = await _repository.fetchRandomCat();
      if (_disposed) return;
      currentCat = cat;
      catStatus = LoadStatus.ready;
    } on CatRepositoryException catch (error) {
      if (_disposed) return;
      catError = error.message;
      catStatus = LoadStatus.error;
    } on Object {
      if (_disposed) return;
      catError = 'Не удалось загрузить кота';
      catStatus = LoadStatus.error;
    }
    _notify();
  }

  Future<void> react({required bool liked}) async {
    if (!canReact) return;
    _reactionLocked = true;
    if (liked) likeCount++;
    await loadCat();
    if (_disposed) return;
    _reactionTimer?.cancel();
    _reactionTimer = Timer(reactionCooldown, () {
      if (_disposed) return;
      _reactionLocked = false;
      _notify();
    });
  }

  Future<void> loadBreeds() async {
    if (breedsStatus == LoadStatus.loading || breeds.isNotEmpty) return;
    breedsStatus = LoadStatus.loading;
    breedsError = null;
    _notify();
    try {
      final loadedBreeds = await _repository.fetchBreeds();
      if (_disposed) return;
      breeds = loadedBreeds;
      breedsStatus = LoadStatus.ready;
    } on CatRepositoryException catch (error) {
      if (_disposed) return;
      breedsError = error.message;
      breedsStatus = LoadStatus.error;
    } on Object {
      if (_disposed) return;
      breedsError = 'Не удалось загрузить каталог пород';
      breedsStatus = LoadStatus.error;
    }
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _reactionTimer?.cancel();
    _repository.dispose();
    super.dispose();
  }
}
