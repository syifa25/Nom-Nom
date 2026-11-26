import 'dart:io';

import 'package:flutter/material.dart';
import 'package:nom_nom/features/my_recipe_form_page.dart';
import 'package:nom_nom/service/my_recipe_service.dart';
import 'package:nom_nom/theme/app_colors.dart';

class MyCreationsPage extends StatefulWidget {
  const MyCreationsPage({super.key});

  @override
  State<MyCreationsPage> createState() => _MyCreationsPageState();
}

class _MyCreationsPageState extends State<MyCreationsPage> {
  List<MyRecipe> _recipes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRecipes();
  }

  Future<void> _loadRecipes() async {
    final recipes = await MyRecipeService.instance.getRecipes();

    if (!mounted) return;

    setState(() {
      _recipes = recipes;
      _isLoading = false;
    });
  }

  Future<void> _openAddRecipe() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const MyRecipeFormPage(),
      ),
    );

    if (result == true) {
      await _loadRecipes();
    }
  }

  Future<bool> _deleteRecipe(MyRecipe recipe) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Resep?'),
        content: Text('Apakah kamu yakin ingin menghapus ${recipe.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return false;

    await MyRecipeService.instance.deleteRecipe(recipe.id);
    await _loadRecipes();

    return true;
  }

  void _showRecipeDetail(MyRecipe recipe) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MyRecipeDetailPage(
          recipe: recipe,
          onDelete: () => _deleteRecipe(recipe),
        ),
      ),
    ).then((_) => _loadRecipes());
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
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.brown,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Kreasi Resep',
          style: TextStyle(
            color: AppColors.brown,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.coral,
              ),
            )
          : _recipes.isEmpty
              ? _buildEmptyState()
              : _buildRecipeList(),
      floatingActionButton: !_isLoading && _recipes.isNotEmpty
          ? FloatingActionButton(
              onPressed: _openAddRecipe,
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

  Widget _buildEmptyState() {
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
              child: const Icon(
                Icons.menu_book_rounded,
                color: AppColors.coral,
                size: 58,
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Anda belum memiliki resep sendiri',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.brown,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 9),
            const Text(
              'Tambahkan resep buatanmu dan simpan di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _openAddRecipe,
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

  Widget _buildRecipeList() {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 100),
      itemCount: _recipes.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final recipe = _recipes[index];

        return Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => _showRecipeDetail(recipe),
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
                  ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: SizedBox(
                      width: 82,
                      height: 82,
                      child: recipe.imagePath != null &&
                              File(recipe.imagePath!).existsSync()
                          ? Image.file(
                              File(recipe.imagePath!),
                              fit: BoxFit.cover,
                            )
                          : Container(
                              color: AppColors.coral.withValues(alpha: 0.12),
                              child: const Icon(
                                Icons.restaurant_menu_rounded,
                                color: AppColors.coral,
                                size: 34,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recipe.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.brown,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          '${recipe.ingredients.length} bahan • ${recipe.steps.length} langkah',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 7),
                        const Text(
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
                  const Icon(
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
}

class MyRecipeDetailPage extends StatelessWidget {
  final MyRecipe recipe;
  final Future<bool> Function() onDelete;

  const MyRecipeDetailPage({
    super.key,
    required this.recipe,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = recipe.imagePath != null &&
        File(recipe.imagePath!).existsSync();

    return Scaffold(
      backgroundColor: AppColors.bgPage,
      appBar: AppBar(
        backgroundColor: AppColors.bgPage,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.brown,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Detail Resep',
          style: TextStyle(
            color: AppColors.brown,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () async {
              final deleted = await onDelete();

              if (deleted && context.mounted) {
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
          if (hasImage)
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.file(
                File(recipe.imagePath!),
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
              child: const Icon(
                Icons.restaurant_menu_rounded,
                color: AppColors.coral,
                size: 60,
              ),
            ),
          const SizedBox(height: 18),
          Text(
            recipe.name,
            style: const TextStyle(
              color: AppColors.brown,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          _sectionTitle('Bahan-bahan'),
          ...recipe.ingredients.map(
            (item) => _detailItem(item, Icons.circle),
          ),
          const SizedBox(height: 20),
          _sectionTitle('Alat yang Digunakan'),
          ...recipe.tools.map(
            (item) => _detailItem(item, Icons.kitchen_rounded),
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
                    decoration: const BoxDecoration(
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
                      style: const TextStyle(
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

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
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
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}