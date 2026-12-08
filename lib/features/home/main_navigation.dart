import 'package:flutter/material.dart';
import 'package:nom_nom/theme/app_colors.dart';
import '../center_notice.dart';
import 'home_page.dart';
import '../chat_page.dart';
import '../favorite_page.dart';
import '../profile_page.dart';
import '../recipe/recipe_builder_page.dart';
final GlobalKey<HomePageState> _homeKey = GlobalKey<HomePageState>();

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  // 0 = Beranda, 1 = Favorit, 2 = Chat AI, 3 = Profil
  int _index = 0;

  final List<Map<String, dynamic>> _favoriteRecipes = [];

  void _toggleFavorite(Map<String, dynamic> recipe) {
    final recipeName = recipe['name'] as String;
    final exists =
    _favoriteRecipes.any((item) => item['name'] == recipe['name']);

    setState(() {
      if (exists) {
        _favoriteRecipes.removeWhere((item) => item['name'] == recipe['name']);
      } else {
        _favoriteRecipes.add(recipe);
      }
    });

    if (exists) {
      showCenterNotice(
        context,
        message: '$recipeName dihapus dari favorit',
        icon: Icons.favorite_border_rounded,
      );
    } else {
      showCenterNotice(
        context,
        message: '$recipeName ditambah ke favorit',
        icon: Icons.favorite_rounded,
      );
    }
  }

  void _onRecipeTap() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const RecipeBuilderPage(),
      ),
    );
  }

  Widget _navItem({
    required IconData icon,
    required int index,
    required String tooltip,
  }) {
    final bool selected = _index == index;

    return Expanded(
      child: IconButton(
        tooltip: tooltip,
        onPressed: () {
          setState(() => _index = index);

          if (index == 0) {
            _homeKey.currentState?.refreshRecipes();
          }
        },
        icon: Icon(
          icon,
          size: 29,
          color: selected ? AppColors.coral : AppColors.brown,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      HomePage(
        key: _homeKey,
        favoriteRecipes: _favoriteRecipes,
        onToggleFavorite: _toggleFavorite,
      ),
      FavoritPage(
        favoriteRecipes: _favoriteRecipes,
        onRemoveFavorite: _toggleFavorite,
      ),
      const ChatPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      backgroundColor: AppColors.bgPage,
      body: SafeArea(
        child: IndexedStack(
          index: _index,
          children: pages,
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: SizedBox(
          height: 96,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Positioned(
                left: 16,
                right: 16,
                bottom: 8,
                child: Container(
                  height: 68,
                  decoration: BoxDecoration(
                    color: AppColors.cream,
                    borderRadius: BorderRadius.circular(40),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.brown.withValues(alpha: 0.12),
                        blurRadius: 12,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      _navItem(
                        icon: _index == 0
                            ? Icons.home_rounded
                            : Icons.home_outlined,
                        index: 0,
                        tooltip: 'Beranda',
                      ),
                      _navItem(
                        icon: _index == 1
                            ? Icons.favorite
                            : Icons.favorite_border,
                        index: 1,
                        tooltip: 'Favorit',
                      ),
                      const SizedBox(width: 64),
                      _navItem(
                        icon: _index == 2
                            ? Icons.chat_bubble
                            : Icons.chat_bubble_outline,
                        index: 2,
                        tooltip: 'Chat AI',
                      ),
                      _navItem(
                        icon: _index == 3
                            ? Icons.person
                            : Icons.person_outline,
                        index: 3,
                        tooltip: 'Profil',
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 0,
                child: Material(
                  color: AppColors.coral,
                  shape: const CircleBorder(),
                  elevation: 6,
                  shadowColor: AppColors.brown.withValues(alpha: 0.3),
                  child: InkWell(
                    onTap: _onRecipeTap,
                    customBorder: const CircleBorder(),
                    child: const SizedBox(
                      width: 66,
                      height: 66,
                      child: Icon(
                        Icons.soup_kitchen_rounded,
                        color: Colors.white,
                        size: 34,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}