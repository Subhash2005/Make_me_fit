import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import '../../providers/user_data_provider.dart';

class JournalTab extends StatelessWidget {
  const JournalTab({super.key});

  @override
  Widget build(BuildContext context) {
    final userData = Provider.of<UserDataProvider>(context);

    final breakfastItems = userData.plannedFoods.where((f) => f.mealCategory == 'breakfast').toList();
    final lunchItems = userData.plannedFoods.where((f) => f.mealCategory == 'lunch').toList();
    final dinnerItems = userData.plannedFoods.where((f) => f.mealCategory == 'dinner').toList();
    final snackItems = userData.plannedFoods.where((f) => f.mealCategory == 'snack').toList();

    int plannedCals = userData.plannedFoods.fold(0, (sum, f) => sum + f.calories);
    int plannedProtein = userData.plannedFoods.fold(0, (sum, f) => sum + f.protein);
    int plannedCarbs = userData.plannedFoods.fold(0, (sum, f) => sum + f.carbs);
    int plannedFats = userData.plannedFoods.fold(0, (sum, f) => sum + f.fats);
    int plannedFiber = userData.plannedFoods.fold(0, (sum, f) => sum + f.fiber);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Journal'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: () {},
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Overall Summary Card
          Card(
            color: Theme.of(context).colorScheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Theme.of(context).primaryColor.withOpacity(0.5), width: 1),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Overall Diet Plan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildMacroStat('Calories', '${userData.eatenCalories} / ${userData.goalCalories}'),
                      _buildMacroStat('Protein', '${userData.eatenProtein} / ${userData.goalProtein}g'),
                      _buildMacroStat('Carbs', '${userData.eatenCarbs} / ${userData.goalCarbs}g'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      _buildMacroStat('Fats', '${userData.eatenFats} / ${userData.goalFats}g'),
                      const SizedBox(width: 32),
                      _buildMacroStat('Fiber', '${userData.eatenFiber} / ${userData.goalFiber}g'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildMealSection(context, 'Breakfast', breakfastItems, userData),
          const SizedBox(height: 16),
          _buildMealSection(context, 'Lunch', lunchItems, userData),
          const SizedBox(height: 16),
          _buildMealSection(context, 'Snacks', snackItems, userData),
          const SizedBox(height: 16),
          _buildMealSection(context, 'Dinner', dinnerItems, userData),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.add),
        label: const Text('Log Food'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
    );
  }

  Widget _buildMealSection(BuildContext context, String mealName, List<FoodItem> items, UserDataProvider userData) {
    int totalCals = items.fold(0, (sum, item) => sum + item.calories);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(mealName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                Text('$totalCals kcal (Planned)', style: const TextStyle(color: Colors.grey)),
              ],
            ),
            const Divider(),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16.0),
                child: Text('No food logged yet.', style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)),
              ),
            ...items.map((food) => _buildFoodItem(context, food, userData)).toList(),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add),
              label: const Text('Add Food'),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildMacroStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }

  Widget _buildFoodItem(BuildContext context, FoodItem food, UserDataProvider userData) {
    bool needsCooking = food.ingredients.length > 1;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        food.name, 
        style: TextStyle(
          decoration: food.isEaten ? TextDecoration.lineThrough : null,
          color: food.isEaten ? Colors.grey : null
        )
      ),
      subtitle: Text(food.servingSize),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (needsCooking)
            IconButton(
              icon: const Icon(Icons.soup_kitchen, color: Colors.orange),
              onPressed: () => _generateRecipe(context, food, userData),
              tooltip: 'Get Recipe',
            ),
          Text('${food.calories} kcal', style: const TextStyle(fontWeight: FontWeight.bold)),
          if (!food.isEaten)
            IconButton(
              icon: const Icon(Icons.check_circle_outline, color: Colors.green),
              onPressed: () {
                userData.markAsEaten(food);
              },
            ),
          if (food.isEaten)
            const Padding(
              padding: EdgeInsets.only(left: 12.0),
              child: Icon(Icons.check_circle, color: Colors.green),
            )
        ],
      ),
    );
  }

  void _generateRecipe(BuildContext context, FoodItem food, UserDataProvider userData) async {
    if (userData.groqApiKey == null || userData.groqApiKey!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('API Key required!')));
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        content: Row(
          children: const [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Expanded(child: Text('Chef AI is writing the recipe...')),
          ],
        ),
      ),
    );

    try {
      final prompt = '''
You are a master chef. The user wants to cook "${food.name}".
The main ingredients are: ${food.ingredients.join(', ')}.
Provide a very brief and simple recipe to make this dish. 
Use clear steps. Keep it concise. No complex markdown.
''';

      final response = await http.post(
        Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${userData.groqApiKey}',
        },
        body: jsonEncode({
          "model": "llama-3.3-70b-versatile",
          "messages": [
            {"role": "user", "content": prompt}
          ]
        }),
      );
      
      if (!context.mounted) return;
      Navigator.pop(context); // close loading dialog

      if (response.statusCode == 200) {
        final resData = jsonDecode(response.body);
        final recipe = resData['choices'][0]['message']['content'] ?? 'No recipe generated.';
        
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text('Recipe: ${food.name}'),
            content: SingleChildScrollView(child: Text(recipe)),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Let\'s Cook!'))
            ],
          ),
        );
      } else {
        throw Exception('API Error: ${response.statusCode}');
      }
    } catch (e) {
      if (!context.mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }
}
