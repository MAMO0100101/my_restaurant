import 'package:flutter/material.dart';

import '../models/food.dart';
import '../theme/app_theme.dart';
import 'food_card.dart';

class FoodGrid extends StatelessWidget {
  final List<Food> foods;
  final bool loading;
  final ValueChanged<Food> onEdit;
  final ValueChanged<String> onDelete;

  const FoodGrid({
    super.key,
    required this.foods,
    required this.loading,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Text(
            'خواردنەکان',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textMuted),
          ),
        ),
        if (loading)
          const Padding(
            padding: EdgeInsets.all(48),
            child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
          )
        else if (foods.isEmpty)
          const Padding(
            padding: EdgeInsets.all(48),
            child: Center(
              child: Column(
                children: [
                  Text('هیچ خواردنێک نەدۆزرایەوە', style: TextStyle(color: AppColors.textMuted)),
                  SizedBox(height: 4),
                  Text('زیادکردنی خواردن دابگرە', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                ],
              ),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.72,
              ),
              itemCount: foods.length,
              itemBuilder: (context, index) {
                final food = foods[index];
                return FoodCard(
                  food: food,
                  onEdit: () => onEdit(food),
                  onDelete: () => onDelete(food.id),
                );
              },
            ),
          ),
      ],
    );
  }
}
