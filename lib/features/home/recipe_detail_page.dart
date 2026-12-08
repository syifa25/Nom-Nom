import 'package:flutter/material.dart';
import 'package:nom_nom/service/meal_plan_service.dart';
import 'package:nom_nom/theme/app_colors.dart';
import 'recipe_data.dart';
import 'package:nom_nom/features/center_notice.dart';

class RecipeDetailPage extends StatelessWidget {
  final Map<String, dynamic> recipe;

  /// Opsional: dipanggil setelah resep berhasil ditambahkan ke Meal Plan.
  final void Function(Map<String, dynamic> recipe)? onAddToMealPlan;

  const RecipeDetailPage({
    super.key,
    required this.recipe,
    this.onAddToMealPlan,
  });

  @override
  Widget build(BuildContext context) {
    final name = recipe['name'] as String? ?? '';
    final category = recipe['category'] as String? ?? '';
    final time = recipe['time'] as String? ?? '-';
    final rating = recipe['rating'] as String? ?? '-';
    final imagePath = recipe['image'] as String? ?? '';

    final fallbackDetail = RecipeData.of(name);
    final recipeIngredients = recipe['ingredients'];
    final recipeTools = recipe['tools'] is List
        ? (recipe['tools'] as List).map((e) => e.toString()).toList()
        : <String>[];
    final recipeSteps = recipe['steps'];
    final detail = RecipeDetail(
      servings: (recipe['servings'] as num?)?.toInt() ?? fallbackDetail.servings,
      ingredients: recipeIngredients is List && recipeIngredients.isNotEmpty
          ? recipeIngredients.map((e) => e.toString()).toList()
          : fallbackDetail.ingredients,
      steps: recipeSteps is List && recipeSteps.isNotEmpty
          ? recipeSteps.map((e) => e.toString()).toList()
          : fallbackDetail.steps,
      tip: fallbackDetail.tip,
    );

    return Scaffold(
      backgroundColor: AppColors.bgPage,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 230,
            backgroundColor: AppColors.coral,
            automaticallyImplyLeading: false,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: Colors.black38,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: (recipe['imageUrl'] is String && (recipe['imageUrl'] as String).isNotEmpty)
                  ? Image.network(
                      recipe['imageUrl'] as String,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _detailImageFallback(),
                    )
                  : Image.asset(
                      imagePath,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _detailImageFallback(),
                    ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: AppColors.brown,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.cream,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.categoryCircle),
                        ),
                        child: Text(
                          category,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brown,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 16,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _metaItem(Icons.access_time, time, AppColors.coral),
                      _metaItem(
                        Icons.star,
                        '$rating (120+ ulasan)',
                        AppColors.categoryCircle,
                      ),
                      _metaItem(
                        Icons.people_outline,
                        '${detail.servings} porsi',
                        AppColors.coral,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Divider(color: AppColors.cream),
                  const SizedBox(height: 14),
                  Text(
                    'Bahan-Bahan',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.brown,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...detail.ingredients.map(_buildIngredient),
                  if (recipeTools.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    Text(
                      'Alat yang Digunakan',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.brown,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...recipeTools.map((tool) => Padding(
                          padding: const EdgeInsets.only(bottom: 9),
                          child: Row(
                            children: [
                              Icon(Icons.kitchen_rounded,
                                  size: 16, color: AppColors.coral),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  tool,
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )),
                  ],
                  const SizedBox(height: 22),
                  Text(
                    'Langkah Pembuatan',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.brown,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...List.generate(
                    detail.steps.length,
                        (i) => _buildStep(i + 1, detail.steps[i]),
                  ),
                  if (detail.tip != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.cream,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.categoryCircle),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.lightbulb_outline,
                            color: AppColors.coral,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              detail.tip!,
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.4,
                                color: AppColors.brown,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: ElevatedButton.icon(
            onPressed: () => _showMealPlanSheet(context, name),
            icon: const Icon(Icons.calendar_today_outlined, size: 20),
            label: const Text('Tambah ke Meal Plan'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.coral,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(54),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _detailImageFallback() => Container(
        color: AppColors.categoryCircle,
        child: Icon(Icons.restaurant, size: 80, color: AppColors.brown),
      );

  void _showMealPlanSheet(BuildContext context, String name) {
    final today = dateOnly(DateTime.now());
    DateTime selectedDate = today;
    String selectedMeal = MealPlanService.mealTypes.first;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (innerContext, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tambah ke Meal Plan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.brown,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Pilih tanggal',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brown,
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: innerContext,
                          initialDate: selectedDate,
                          firstDate: today,
                          lastDate: today.add(const Duration(days: 365)),
                          helpText: 'Pilih Tanggal Rencana Masak',
                          builder: (pickerContext, child) {
                            return Theme(
                              data: Theme.of(pickerContext).copyWith(
                                colorScheme: ColorScheme.light(
                                  primary: AppColors.coral,
                                  onPrimary: Colors.white,
                                  surface: AppColors.bgPage,
                                  onSurface: AppColors.brown,
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );

                        if (picked != null) {
                          setSheetState(() {
                            selectedDate = dateOnly(picked);
                          });
                        }
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.bgPage,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.cream),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.calendar_month_rounded,
                              color: AppColors.coral,
                              size: 22,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                formatMealDate(selectedDate),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.brown,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.edit_calendar_outlined,
                              color: AppColors.brown,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Waktu makan',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brown,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: MealPlanService.mealTypes.map((meal) {
                        final isSelected = meal == selectedMeal;
                        return ChoiceChip(
                          label: Text(meal),
                          selected: isSelected,
                          showCheckmark: false,
                          selectedColor: AppColors.coral,
                          backgroundColor: AppColors.bgPage,
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.white : AppColors.brown,
                          ),
                          onSelected: (_) {
                            setSheetState(() => selectedMeal = meal);
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          final added = MealPlanService.instance.add(
                            recipe: recipe,
                            date: selectedDate,
                            mealType: selectedMeal,
                          );
                          Navigator.pop(sheetContext);

                          if (added) {
                            onAddToMealPlan?.call(recipe);
                          }

                          showCenterNotice(
                            context,
                            message: added
                                ? '$name ditambahkan ke rencana masak'
                                : '$name sudah ada di rencana masak',
                            icon: Icons.check_circle_rounded,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.coral,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          textStyle: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: const Text('Simpan ke Meal Plan'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _metaItem(IconData icon, String text, Color iconColor) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 5),
        Text(
          text,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.brown,
          ),
        ),
      ],
    );
  }

  Widget _buildIngredient(String text) {
    if (text.startsWith('# ')) {
      return Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 6),
        child: Text(
          text.substring(2),
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.coral,
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 7),
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: AppColors.coral,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14.5,
                height: 1.4,
                color: AppColors.brown,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep(int number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 13,
            backgroundColor: AppColors.categoryCircle,
            child: Text(
              '$number',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.brown,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 14.5,
                  height: 1.45,
                  color: AppColors.brown,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}