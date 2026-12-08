
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RecipeService {
  RecipeService._();

  static final RecipeService instance = RecipeService._();

  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> getHomeRecipes() async {
    try {
      final rows = await _client
          .from('recipes')
          .select('''
            id,
            title,
            description,
            image_url,
            source,
            category,
            cooking_time_minutes,
            servings,
            instructions,
            recipe_ingredients(name, quantity, unit),
            recipe_tools(name)
          ''')
          .order('created_at', ascending: false);

      debugPrint('JUMLAH RESEP SUPABASE: ${rows.length}');

      return (rows as List).map((row) {
        final data = Map<String, dynamic>.from(row as Map);

        // Mengolah instruksi memasak.
        final rawInstructions = data['instructions'];
        List<String> steps = [];

        if (rawInstructions is List) {
          steps = rawInstructions
              .map((e) => e.toString())
              .where((e) => e.trim().isNotEmpty)
              .toList();
        } else if (rawInstructions is String &&
            rawInstructions.trim().isNotEmpty) {
          try {
            final decoded = jsonDecode(rawInstructions);

            if (decoded is List) {
              steps = decoded
                  .map((e) => e.toString())
                  .where((e) => e.trim().isNotEmpty)
                  .toList();
            } else {
              steps = [rawInstructions];
            }
          } catch (_) {
            steps = rawInstructions
                .split('\n')
                .where((e) => e.trim().isNotEmpty)
                .toList();
          }
        }

        // Mengolah bahan beserta jumlah dan satuannya.
        final rawIngredients = data['recipe_ingredients'];

        final ingredients = rawIngredients is List
            ? rawIngredients.map((item) {
                final ingredient = Map<String, dynamic>.from(item as Map);

                final name = ingredient['name']?.toString() ?? '';
                final quantity =
                    ingredient['quantity']?.toString().trim() ?? '';
                final unit = ingredient['unit']?.toString().trim() ?? '';

                if (quantity.isEmpty && unit.isEmpty) {
                  return name;
                }

                final amount = [quantity, unit]
                    .where((value) => value.isNotEmpty)
                    .join(' ');

                return '$amount - $name';
              }).where((name) => name.trim().isNotEmpty).toList()
            : <String>[];

        // Mengolah alat masak.
        final rawTools = data['recipe_tools'];

        final tools = rawTools is List
            ? rawTools.map((item) {
                final tool = Map<String, dynamic>.from(item as Map);
                return tool['name']?.toString() ?? '';
              }).where((name) => name.trim().isNotEmpty).toList()
            : <String>[];

        final title = data['title']?.toString() ?? 'Tanpa judul';
        final minutes = data['cooking_time_minutes'];

        return <String, dynamic>{
          'id': data['id'],
          'name': title,
          'category': data['category']?.toString() ?? 'Lainnya',
          'time': minutes == null ? '-' : '$minutes menit',
          'rating': '4.8',
          'imageUrl': data['image_url'],
          'image': _fallbackImage(title),
          'description': data['description']?.toString() ??
              'Resep yang dibagikan di Nom-Nom.',
          'source': data['source']?.toString() ?? 'community',
          'servings': data['servings'] ?? 1,
          'ingredients': ingredients,
          'tools': tools,
          'steps': steps,
        };
      }).toList();
    } catch (error, stackTrace) {
      debugPrint('ERROR LOAD RECIPES: $error');
      debugPrint('$stackTrace');
      rethrow;
    }
  }

  String? _fallbackImage(String title) {
    const images = <String, String>{
      'Nasi Goreng': 'assets/Menu/nasi_goreng.jpg',
      'Mie Goreng': 'assets/Menu/mie_goreng.jpg',
      'Ayam Goreng': 'assets/Menu/ayam_goreng.jpg',
      'Ayam Bakar': 'assets/Menu/ayam_bakar.jpg',
      'Rendang': 'assets/Menu/rendang.jpg',
      'Soto Ayam': 'assets/Menu/soto_ayam.jpg',
      'Bakso': 'assets/Menu/bakso.jpg',
      'Seblak': 'assets/Menu/seblak.jpg',
      'Capcay': 'assets/Menu/capcay.jpg',
      'Sayur Asem': 'assets/Menu/sayur_asem.jpg',
      'Gado-Gado': 'assets/Menu/gado_gado.jpg',
      'Kwetiau Goreng': 'assets/Menu/kwetiau_goreng.jpg',
      'Spaghetti Bolognese': 'assets/Menu/spaghetti_bolognese.jpg',
      'Macaroni Schotel': 'assets/Menu/macaroni_schotel.jpg',
      'Pancake': 'assets/Menu/pancake.jpg',
      'French Toast': 'assets/Menu/french_toast.jpg',
      'Omelet': 'assets/Menu/omelet.jpg',
      'Sup Ayam': 'assets/Menu/sup_ayam.jpg',
      'Tumis Kangkung': 'assets/Menu/tumis_kangkung.jpg',
      'Pisang Goreng': 'assets/Menu/pisang_goreng.jpg',
    };

    return images[title];
  }
}
