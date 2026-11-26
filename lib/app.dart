import 'package:flutter/material.dart';

import 'controllers/app_controller.dart';
import 'data/cat_repository.dart';
import 'screens/breeds_screen.dart';
import 'screens/home_screen.dart';

class CatTinderApp extends StatefulWidget {
  const CatTinderApp({super.key, required this.repository});
  final CatRepository repository;

  @override
  State<CatTinderApp> createState() => _CatTinderAppState();
}

class _CatTinderAppState extends State<CatTinderApp> {
  late final AppController _controller;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _controller = AppController(widget.repository);
    _controller.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Кототиндер',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE84275)),
        scaffoldBackgroundColor: const Color(0xFFFFF9FA),
        useMaterial3: true,
        cardTheme: const CardThemeData(elevation: 1),
      ),
      home: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => Scaffold(
          body: IndexedStack(
            index: _tab,
            children: [
              HomeScreen(controller: _controller),
              BreedsScreen(controller: _controller),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (value) => setState(() => _tab = value),
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.pets_outlined),
                selectedIcon: Icon(Icons.pets),
                label: 'Коты',
              ),
              NavigationDestination(
                icon: const _BreedsTabIcon(selected: false),
                selectedIcon: const _BreedsTabIcon(selected: true),
                label: 'Породы',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BreedsTabIcon extends StatelessWidget {
  const _BreedsTabIcon({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      identifier: 'breeds_tab',
      child: Icon(
        selected ? Icons.menu_book_rounded : Icons.menu_book_outlined,
        key: const Key('breeds_tab'),
      ),
    );
  }
}
