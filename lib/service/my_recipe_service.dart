
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MyRecipe {
  final String id;
  final String name;
  final String? imagePath;
  final String? imageUrl;
  final List<String> ingredients;
  final List<String> tools;
  final List<String> steps;
  final DateTime createdAt;
  final bool isCloud;

  const MyRecipe({
    required this.id,
    required this.name,
    this.imagePath,
    this.imageUrl,
    required this.ingredients,
    required this.tools,
    required this.steps,
    required this.createdAt,
    this.isCloud = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'imagePath': imagePath,
        'ingredients': ingredients,
        'tools': tools,
        'steps': steps,
        'createdAt': createdAt.toIso8601String(),
      };

  factory MyRecipe.fromJson(Map<String, dynamic> json) {
    return MyRecipe(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      imagePath: json['imagePath']?.toString(),
      ingredients: List<String>.from(json['ingredients'] ?? []),
      tools: List<String>.from(json['tools'] ?? []),
      steps: List<String>.from(json['steps'] ?? []),
      createdAt: DateTime.tryParse(
            json['createdAt']?.toString() ?? '',
          ) ??
          DateTime.now(),
    );
  }

  factory MyRecipe.fromSupabase(Map<String, dynamic> row) {
    List<String> readRelated(String key) {
      final values = row[key];

      if (values is! List) return [];

      return values.whereType<Map>().map((item) {
        final name = item['name']?.toString().trim() ?? '';

        if (name.isEmpty) return '';

        if (key == 'recipe_ingredients') {
          final quantity = item['quantity']?.toString().trim() ?? '';
          final unit = item['unit']?.toString().trim() ?? '';

          final detail = [
            quantity,
            unit,
          ].where((value) => value.isNotEmpty).join(' ');

          return detail.isEmpty ? name : '$detail - $name';
        }

        return name;
      }).where((value) => value.isNotEmpty).toList();
    }

    List<String> readSteps(dynamic value) {
      if (value is List) {
        return value.map((e) => e.toString()).toList();
      }

      if (value is! String || value.trim().isEmpty) {
        return [];
      }

      try {
        final decoded = jsonDecode(value);

        if (decoded is List) {
          return decoded.map((e) => e.toString()).toList();
        }
      } catch (_) {
        // Format lama berupa teks biasa.
      }

      return value
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    return MyRecipe(
      id: row['id']?.toString() ?? '',
      name: row['title']?.toString() ?? '',
      imageUrl: row['image_url']?.toString(),
      ingredients: readRelated('recipe_ingredients'),
      tools: readRelated('recipe_tools'),
      steps: readSteps(row['instructions']),
      createdAt: DateTime.tryParse(
            row['created_at']?.toString() ?? '',
          ) ??
          DateTime.now(),
      isCloud: true,
    );
  }
}

class MyRecipeService {
  MyRecipeService._();

  static final MyRecipeService instance = MyRecipeService._();

  final SupabaseClient _client = Supabase.instance.client;

  String get _storageKey {
    final userId = _client.auth.currentUser?.id;
    return 'my_recipes_${userId ?? 'guest'}';
  }

  Future<List<MyRecipe>> _getLocalRecipes() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(_storageKey) ?? [];

    final recipes = <MyRecipe>[];

    for (final item in data) {
      try {
        final decoded = jsonDecode(item);

        if (decoded is Map<String, dynamic>) {
          recipes.add(MyRecipe.fromJson(decoded));
        } else if (decoded is Map) {
          recipes.add(
            MyRecipe.fromJson(Map<String, dynamic>.from(decoded)),
          );
        }
      } catch (error) {
        debugPrint('Gagal membaca resep lokal: $error');
      }
    }

    return recipes;
  }

  Future<List<MyRecipe>> getRecipes() async {
    final localRecipes = await _getLocalRecipes();
    final userId = _client.auth.currentUser?.id;

    if (userId == null) {
      return localRecipes;
    }

    try {
      final rows = await _client
          .from('recipes')
          .select(
            'id, title, image_url, instructions, created_at, '
            'recipe_ingredients(name, quantity, unit), '
            'recipe_tools(name)',
          )
          .eq('user_id', userId)
          .eq('source', 'community')
          .order('created_at', ascending: false);

      final cloudRecipes = (rows as List)
          .map(
            (row) => MyRecipe.fromSupabase(
              Map<String, dynamic>.from(row as Map),
            ),
          )
          .toList();

      // Pertahankan resep lokal lama yang belum ada di cloud.
      final cloudIds = cloudRecipes.map((e) => e.id).toSet();

      final legacyRecipes = localRecipes
          .where((recipe) => !cloudIds.contains(recipe.id))
          .toList();

      final allRecipes = [...cloudRecipes, ...legacyRecipes];

      allRecipes.sort(
        (a, b) => b.createdAt.compareTo(a.createdAt),
      );

      return allRecipes;
    } catch (error, stackTrace) {
      debugPrint('Gagal mengambil resep Supabase: $error');
      debugPrintStack(stackTrace: stackTrace);

      // Jika internet bermasalah, resep lokal tetap bisa dibuka.
      return localRecipes;
    }
  }

  Future<void> addRecipe(MyRecipe recipe) async {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw Exception(
        'Silakan login terlebih dahulu untuk menyimpan resep.',
      );
    }

    String? imageUrl;
    String? uploadedPath;
    String? recipeId;

    try {
      // Upload foto jika pengguna memilih foto.
      if (recipe.imagePath != null && recipe.imagePath!.isNotEmpty) {
        final imageBytes = base64Decode(recipe.imagePath!);

        uploadedPath =
            'community/${user.id}/${DateTime.now().microsecondsSinceEpoch}.jpg';

        await _client.storage.from('recipe-images').uploadBinary(
              uploadedPath,
              imageBytes,
              fileOptions: const FileOptions(
                contentType: 'image/jpeg',
              ),
            );

        imageUrl = _client.storage
            .from('recipe-images')
            .getPublicUrl(uploadedPath);
      }

      // Simpan data utama resep.
      final inserted = await _client
          .from('recipes')
          .insert({
            'user_id': user.id,
            'title': recipe.name.trim(),
            'description': null,
            'image_url': imageUrl,
            'instructions': jsonEncode(recipe.steps),
            'source': 'community',
            'category': 'Lainnya',
            'servings': 1,
          })
          .select('id')
          .single();

      recipeId = inserted['id'].toString();

      // Simpan bahan.
      if (recipe.ingredients.isNotEmpty) {
        await _client.from('recipe_ingredients').insert(
              recipe.ingredients
                  .where((item) => item.trim().isNotEmpty)
                  .map(
                    (item) => {
                      'recipe_id': recipeId,
                      'name': item.trim(),
                    },
                  )
                  .toList(),
            );
      }

      // Simpan alat.
      if (recipe.tools.isNotEmpty) {
        await _client.from('recipe_tools').insert(
              recipe.tools
                  .where((item) => item.trim().isNotEmpty)
                  .map(
                    (item) => {
                      'recipe_id': recipeId,
                      'name': item.trim(),
                    },
                  )
                  .toList(),
            );
      }

      debugPrint('Resep berhasil disimpan: $recipeId');
    } catch (error, stackTrace) {
      debugPrint('Gagal menyimpan resep: $error');
      debugPrintStack(stackTrace: stackTrace);

      // Coba hapus data resep jika proses penyimpanan gagal.
      if (recipeId != null) {
        try {
          await _client
              .from('recipes')
              .delete()
              .eq('id', recipeId)
              .eq('user_id', user.id);
        } catch (cleanupError) {
          debugPrint('Gagal membersihkan data resep: $cleanupError');
        }
      }

      // Bersihkan foto yang sudah terupload.
      if (uploadedPath != null) {
        try {
          await _client.storage
              .from('recipe-images')
              .remove([uploadedPath]);
        } catch (cleanupError) {
          debugPrint('Gagal membersihkan foto: $cleanupError');
        }
      }

      rethrow;
    }
  }

  Future<void> deleteRecipe(MyRecipe recipe) async {
    if (recipe.isCloud) {
      final userId = _client.auth.currentUser?.id;

      if (userId == null) {
        throw Exception('Silakan login kembali.');
      }

      await _client
          .from('recipes')
          .delete()
          .eq('id', recipe.id)
          .eq('user_id', userId)
          .eq('source', 'community');

      // Hapus foto dari Storage jika ada.
      final imageUrl = recipe.imageUrl;

      if (imageUrl != null && imageUrl.isNotEmpty) {
        try {
          final segments = Uri.parse(imageUrl).pathSegments;
          final bucketIndex = segments.indexOf('recipe-images');

          if (bucketIndex >= 0 &&
              bucketIndex + 1 < segments.length) {
            final storagePath =
                segments.skip(bucketIndex + 1).join('/');

            await _client.storage
                .from('recipe-images')
                .remove([storagePath]);
          }
        } catch (error) {
          debugPrint('Foto gagal dihapus dari Storage: $error');
        }
      }

      return;
    }

    // Hapus resep lama yang masih tersimpan secara lokal.
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(_storageKey) ?? [];

    data.removeWhere((item) {
      try {
        final decoded = jsonDecode(item);

        return decoded is Map && decoded['id']?.toString() == recipe.id;
      } catch (_) {
        return false;
      }
    });

    await prefs.setStringList(_storageKey, data);
  }
}
