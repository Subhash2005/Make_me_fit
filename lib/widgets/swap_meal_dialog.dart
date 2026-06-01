import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_data_provider.dart';

class SwapMealDialog extends StatelessWidget {
  final FoodItem newFood;

  const SwapMealDialog({super.key, required this.newFood});

  @override
  Widget build(BuildContext context) {
    final userData = Provider.of<UserDataProvider>(context);
    final uneatenMeals = userData.plannedFoods.where((f) => !f.isEaten).toList();

    return AlertDialog(
      title: const Text('Swap with which meal?'),
      content: uneatenMeals.isEmpty
          ? const Text('You have no planned meals left to swap! Log it as an extra snack instead.')
          : SizedBox(
              width: double.maxFinite,
              height: 300,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: uneatenMeals.length,
                itemBuilder: (ctx, index) {
                  final meal = uneatenMeals[index];
                  final isHigherCals = newFood.calories > meal.calories;
                  final calDiff = (newFood.calories - meal.calories).abs();
                  
                  return Card(
                    color: Theme.of(context).primaryColor.withOpacity(0.05),
                    child: ListTile(
                      title: Text('${meal.name} (${meal.mealCategory})', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('${meal.calories} kcal | ${meal.protein}g Pro\n'
                          '${isHigherCals ? "+$calDiff kcal" : "-$calDiff kcal"} if swapped',
                          style: TextStyle(color: isHigherCals ? Colors.red : Colors.green)),
                      trailing: const Icon(Icons.swap_horiz, color: Colors.blueAccent),
                      onTap: () {
                        userData.swapFood(meal, newFood);
                        Navigator.pop(context, true); // true = swapped
                      },
                    ),
                  );
                },
              ),
            ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false), // false = cancelled
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
