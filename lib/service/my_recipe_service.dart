import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nom_nom/service/auth_service.dart';

class MyRecipe {
  final String id;
  final String name;
  final String? imagePath;
  final List<String> ingredients;
  final List<String> tools;
  final List<String> steps;
  final DateTime createdAt;

  const MyRecipe({
    required this.id,
    required this.name,
    this.imagePath,
    required this.ingredients,
    required this.tools,
    required this.steps,
    required this.createdAt,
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
      id: json['id'],
      name: json['name'] ?? '',
      imagePath: json['imagePath'],
      ingredients: List<String>.from(json['ingredients'] ?? []),
      tools: List<String>.from(json['tools'] ?? []),
      steps: List<String>.from(json['steps'] ?? []),
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}

class MyRecipeService {
  MyRecipeService._();

  static final MyRecipeService instance = MyRecipeService._();

  String get _storageKey {
    final userId = AuthService.instance.currentUser?.id;
    return 'my_recipes_${userId ?? 'guest'}';
  }

  Future<List<MyRecipe>> getRecipes() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(_storageKey) ?? [];

    final recipes = <MyRecipe>[];

    for (final item in data) {
      try {
        recipes.add(
          MyRecipe.fromJson(jsonDecode(item)),
        );
      } catch (_) {}
    }

    recipes.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return recipes;
  }

  Future<void> addRecipe(MyRecipe recipe) async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(_storageKey) ?? [];

    data.add(jsonEncode(recipe.toJson()));

    await prefs.setStringList(_storageKey, data);
  }

  Future<void> deleteRecipe(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(_storageKey) ?? [];

    data.removeWhere((item) {
      try {
        return jsonDecode(item)['id'] == id;
      } catch (_) {
        return false;
      }
    });

    await prefs.setStringList(_storageKey, data);
  }
}