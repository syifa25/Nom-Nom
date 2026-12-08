
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:nom_nom/features/my_recipe_form_page.dart';
import 'package:nom_nom/service/my_recipe_service.dart';
import 'package:nom_nom/theme/app_colors.dart';

Uint8List? _recipeImage(String? data) {
  if (data == null || data.isEmpty) return null;

  try {
    return base64Decode(data);
  } catch (_) {
    return null;
  }
}

class MyCreationsPage extends StatefulWidget {
  const MyCreationsPage({super.key});

  @override
  State<MyCreationsPage> createState() => _MyCreationsPageState();
}

class _MyCreationsPageState extends State<MyCreationsPage> {
  List<MyRecipe> _recipes = [];
  bool _loading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadRecipes();
  }

  Future<void> _loadRecipes() async {
    if (!mounted) return;

    setState(() {
      _loading = true;
      _loadError = null;
    });

    try {
      final recipes = await MyRecipeService.instance.getRecipes();

      if (!mounted) return;

      setState(() {
        _recipes = recipes;
        _loading = false;
      });
    } catch (error) {
      debugPrint('Gagal memuat Kreasi Resep: $error');

      if (!mounted) return;

      setState(() {
        _loadError = 'Gagal memuat resep. Periksa koneksi internet.';
        _loading = false;
      });
    }
  }

  Future<void> _addRecipe() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const MyRecipeFormPage(),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      await _loadRecipes();
    }
  }

  Future<bool> _deleteRecipe(MyRecipe recipe) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Resep?'),
        content: Text(
          'Apakah kamu yakin ingin menghapus ${recipe.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return false;

    try {
      await MyRecipeService.instance.deleteRecipe(recipe);

      if (!mounted) return false;

      await _loadRecipes();

      if (!mounted) return false;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Resep berhasil dihapus.'),
        ),
      );

      return true;
    } catch (error) {
      debugPrint('Gagal menghapus resep: $error');

      if (!mounted) return false;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Resep gagal dihapus. Coba lagi.'),
        ),
      );

      return false;
    }
  }

  void _openDetail(MyRecipe recipe) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MyRecipeDetailPage(
          recipe: recipe,
          onDelete: () => _deleteRecipe(recipe),
        ),
      ),
    ).then((_) {
      if (mounted) _loadRecipes();
    });
  }

  Widget _placeholder({double size = 34}) {
    return Container(
      color: AppColors.coral.withValues(alpha: 0.12),
      child: Icon(
        Icons.restaurant_menu_rounded,
        color: AppColors.coral,
        size: size,
      ),
    );
  }

  Widget _image(
    MyRecipe recipe, {
    double height = 82,
    double width = 82,
  }) {
    final bytes = _recipeImage(recipe.imagePath);
    Widget child;

    if (recipe.imageUrl != null && recipe.imageUrl!.isNotEmpty) {
      child = Image.network(
        recipe.imageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    } else if (bytes != null) {
      child = Image.memory(
        bytes,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    } else {
      child = _placeholder();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(13),
      child: SizedBox(
        height: height,
        width: width,
        child: child,
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 116,
              height: 116,
              decoration: BoxDecoration(
                color: AppColors.coral.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.menu_book_rounded,
                color: AppColors.coral,
                size: 58,
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Anda belum memiliki resep sendiri',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.brown,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 9),
            Text(
              'Tambahkan resep buatanmu dan simpan di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _addRecipe,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah Resep'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.coral,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _recipeList() {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 100),
      itemCount: _recipes.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final recipe = _recipes[index];

        return Material(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => _openDetail(recipe),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFFE8D8C8),
                ),
              ),
              child: Row(
                children: [
                  _image(recipe),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recipe.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.brown,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          '${recipe.ingredients.length} bahan • '
                          '${recipe.steps.length} langkah',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          'Lihat resep',
                          style: TextStyle(
                            color: AppColors.coral,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _errorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 55,
              color: AppColors.coral,
            ),
            const SizedBox(height: 16),
            Text(
              _loadError ?? 'Terjadi kesalahan.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.brown,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _loadRecipes,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.coral,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      appBar: AppBar(
        backgroundColor: AppColors.bgPage,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            color: AppColors.brown,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Kreasi Resep',
          style: TextStyle(
            color: AppColors.brown,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _loading
          ? Center(
              child: CircularProgressIndicator(
                color: AppColors.coral,
              ),
            )
          : _loadError != null
              ? _errorState()
              : _recipes.isEmpty
                  ? _emptyState()
                  : _recipeList(),
      floatingActionButton: !_loading &&
              _loadError == null &&
              _recipes.isNotEmpty
          ? FloatingActionButton(
              onPressed: _addRecipe,
              backgroundColor: AppColors.coral,
              foregroundColor: Colors.white,
              elevation: 5,
              shape: const CircleBorder(),
              child: const Icon(
                Icons.add_rounded,
                size: 32,
              ),
            )
          : null,
      floatingActionButtonLocation:
          FloatingActionButtonLocation.centerFloat,
    );
  }
}

class MyRecipeDetailPage extends StatelessWidget {
  final MyRecipe recipe;
  final Future<bool> Function() onDelete;

  const MyRecipeDetailPage({
    super.key,
    required this.recipe,
    required this.onDelete,
  });

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          color: AppColors.brown,
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _detailItem(String text, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(
            icon,
            size: 12,
            color: AppColors.coral,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _recipeImage(recipe.imagePath);

    return Scaffold(
      backgroundColor: AppColors.bgPage,
      appBar: AppBar(
        backgroundColor: AppColors.bgPage,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            color: AppColors.brown,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Detail Resep',
          style: TextStyle(
            color: AppColors.brown,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () async {
              if (await onDelete() && context.mounted) {
                Navigator.pop(context);
              }
            },
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: Colors.red,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
        children: [
          if (recipe.imageUrl != null &&
              recipe.imageUrl!.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.network(
                recipe.imageUrl!,
                height: 210,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 150,
                  color: AppColors.coral.withValues(alpha: 0.12),
                  child: Icon(
                    Icons.restaurant_menu_rounded,
                    color: AppColors.coral,
                    size: 60,
                  ),
                ),
              ),
            )
          else if (bytes != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.memory(
                bytes,
                height: 210,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            )
          else
            Container(
              height: 150,
              decoration: BoxDecoration(
                color: AppColors.coral.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                Icons.restaurant_menu_rounded,
                color: AppColors.coral,
                size: 60,
              ),
            ),
          const SizedBox(height: 18),
          Text(
            recipe.name,
            style: TextStyle(
              color: AppColors.brown,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          _sectionTitle('Bahan-bahan'),
          ...recipe.ingredients.map(
            (e) => _detailItem(e, Icons.circle),
          ),
          const SizedBox(height: 20),
          _sectionTitle('Alat yang Digunakan'),
          ...recipe.tools.map(
            (e) => _detailItem(e, Icons.kitchen_rounded),
          ),
          const SizedBox(height: 20),
          _sectionTitle('Langkah-langkah'),
          ...List.generate(
            recipe.steps.length,
            (index) => Padding(
              padding: const EdgeInsets.only(bottom: 13),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.coral,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      recipe.steps[index],
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
