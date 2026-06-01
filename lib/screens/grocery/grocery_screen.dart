import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/user_data_provider.dart';
import '../../widgets/custom_button.dart';

class GroceryScreen extends StatefulWidget {
  const GroceryScreen({super.key});

  @override
  State<GroceryScreen> createState() => _GroceryScreenState();
}

class _GroceryScreenState extends State<GroceryScreen> {
  final Set<int> _selectedDishes = {};
  final Set<String> _selectedIngredients = {};

  Future<void> _launchAppUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not launch $urlString')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userData = Provider.of<UserDataProvider>(context);
    final totalCost = userData.plannedFoods.fold(0.0, (sum, item) => sum + item.price);
    
    // Compile flattened unique ingredients list
    Set<String> uniqueIngredients = {};
    for (var food in userData.plannedFoods) {
      uniqueIngredients.addAll(food.ingredients);
    }
    List<String> ingredientsList = uniqueIngredients.toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Buy Today\'s Diet'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Order Dishes'),
              Tab(text: 'Buy Ingredients'),
            ],
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                color: Theme.of(context).colorScheme.surface,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text('Budget Analysis', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Your Daily Budget:'),
                          Text('₹${userData.dailyBudget.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Cost of Diet Plan:'),
                          Text('₹${totalCost.toInt()}', style: TextStyle(fontWeight: FontWeight.bold, color: totalCost <= userData.dailyBudget ? Colors.green : Colors.red)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  // TAB 1: ORDER DISHES
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('Prepared Meals (Select to Search)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Expanded(
                          child: ListView.builder(
                            itemCount: userData.plannedFoods.length,
                            itemBuilder: (context, index) {
                              final food = userData.plannedFoods[index];
                              return CheckboxListTile(
                                secondary: const Icon(Icons.fastfood, color: Colors.orange),
                                title: Text(food.name),
                                subtitle: Text('${food.mealCategory.toUpperCase()} - ₹${food.price.toInt()}'),
                                value: _selectedDishes.contains(index),
                                onChanged: (bool? value) {
                                  setState(() {
                                    if (value == true) {
                                      _selectedDishes.add(index);
                                    } else {
                                      _selectedDishes.remove(index);
                                    }
                                  });
                                },
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: CustomButton(
                                text: 'Order on Swiggy',
                                backgroundColor: Colors.deepOrange,
                                onPressed: () {
                                  if (_selectedDishes.isEmpty) {
                                    _launchAppUrl('https://www.swiggy.com/');
                                  } else {
                                    final query = _selectedDishes.map((i) => userData.plannedFoods[i].name).join(' ');
                                    _launchAppUrl('https://www.swiggy.com/search?query=${Uri.encodeComponent(query)}');
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: CustomButton(
                                text: 'Order on Zomato',
                                backgroundColor: Colors.red,
                                onPressed: () {
                                  if (_selectedDishes.isEmpty) {
                                    _launchAppUrl('https://www.zomato.com/');
                                  } else {
                                    final query = _selectedDishes.map((i) => userData.plannedFoods[i].name).join(' ');
                                    _launchAppUrl('https://www.zomato.com/search?q=${Uri.encodeComponent(query)}');
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),

                  // TAB 2: BUY INGREDIENTS
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('Raw Ingredients (Select to Search)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Expanded(
                          child: ListView.builder(
                            itemCount: ingredientsList.length,
                            itemBuilder: (context, index) {
                              final ingredient = ingredientsList[index];
                              return CheckboxListTile(
                                secondary: const Icon(Icons.shopping_basket, color: Colors.green),
                                title: Text(ingredient),
                                value: _selectedIngredients.contains(ingredient),
                                onChanged: (bool? value) {
                                  setState(() {
                                    if (value == true) {
                                      _selectedIngredients.add(ingredient);
                                    } else {
                                      _selectedIngredients.remove(ingredient);
                                    }
                                  });
                                },
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: CustomButton(
                                text: 'Buy on Instamart',
                                backgroundColor: Colors.orange,
                                onPressed: () {
                                  if (_selectedIngredients.isEmpty) {
                                    _launchAppUrl('https://www.swiggy.com/instamart');
                                  } else {
                                    final query = _selectedIngredients.join(' ');
                                    _launchAppUrl('https://www.swiggy.com/instamart/search?custom_back=true&query=${Uri.encodeComponent(query)}');
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: CustomButton(
                                text: 'Buy on Blinkit',
                                backgroundColor: Colors.amber,
                                onPressed: () {
                                  if (_selectedIngredients.isEmpty) {
                                    _launchAppUrl('https://blinkit.com/');
                                  } else {
                                    final query = _selectedIngredients.join(' ');
                                    _launchAppUrl('https://blinkit.com/s/?q=${Uri.encodeComponent(query)}');
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
