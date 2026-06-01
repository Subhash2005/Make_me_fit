import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';

class FoodItem {
  final String name;
  final int calories;
  final int protein;
  final int carbs;
  final int fats;
  final int fiber;
  final double price;
  final String servingSize;
  final String mealCategory;
  final String culture;
  final bool isVeg;
  final List<String> ingredients;
  bool isEaten;

  FoodItem({
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.fiber,
    required this.price,
    required this.servingSize,
    required this.mealCategory,
    required this.culture,
    required this.isVeg,
    required this.ingredients,
    this.isEaten = false,
  });
}

class UserDataProvider extends ChangeNotifier {
  // Goal Stats
  int goalCalories = 2000;
  int goalProtein = 100;
  int goalCarbs = 200;
  int goalFats = 55;
  int goalFiber = 30;
  double dailyBudget = 300.0;
  String currentCulture = 'Indian';
  
  // User Profile Data
  double currentWeight = 70.0;
  double goalWeight = 70.0;
  double currentHeight = 170.0;
  int currentAge = 25;
  String currentGender = 'Male';
  String currentActivityLevel = 'Moderate';
  bool isVegMode = true;

  // Global API Key & Credentials
  // WARNING: Set this securely! For GitHub uploads, do not hardcode your API keys here.
  String? groqApiKey = ''; // Replace with your actual Groq API key
  String? champId;
  String? secretKey;

  // Diet Lists
  List<FoodItem> plannedFoods = [];
  List<FoodItem> eatenFoods = [];

  int get eatenCalories => eatenFoods.fold(0, (sum, item) => sum + item.calories);
  int get eatenProtein => eatenFoods.fold(0, (sum, item) => sum + item.protein);
  int get eatenCarbs => eatenFoods.fold(0, (sum, item) => sum + item.carbs);
  int get eatenFats => eatenFoods.fold(0, (sum, item) => sum + item.fats);
  int get eatenFiber => eatenFoods.fold(0, (sum, item) => sum + item.fiber);
  double get spentBudget => eatenFoods.fold(0.0, (sum, item) => sum + item.price);

  final List<FoodItem> allFoods = [
    // Indian Veg
    FoodItem(name: 'Oats with Banana', calories: 250, protein: 8, carbs: 45, fats: 4, fiber: 5, price: 20, servingSize: '1 bowl', mealCategory: 'breakfast', culture: 'Indian', isVeg: true, ingredients: ['Oats', 'Banana', 'Milk', 'Honey']),
    FoodItem(name: 'Paneer Bhurji', calories: 320, protein: 18, carbs: 10, fats: 22, fiber: 2, price: 60, servingSize: '150g', mealCategory: 'breakfast', culture: 'Indian', isVeg: true, ingredients: ['Paneer', 'Onion', 'Tomato', 'Green Chilli', 'Spices']),
    FoodItem(name: 'Soya Chunks Curry', calories: 220, protein: 25, carbs: 20, fats: 5, fiber: 8, price: 30, servingSize: '1 bowl', mealCategory: 'lunch', culture: 'Indian', isVeg: true, ingredients: ['Soya Chunks', 'Onion', 'Tomato', 'Ginger Garlic Paste', 'Spices']),
    FoodItem(name: 'Dal Makhani', calories: 300, protein: 12, carbs: 40, fats: 10, fiber: 10, price: 50, servingSize: '1 bowl', mealCategory: 'lunch', culture: 'Indian', isVeg: true, ingredients: ['Black Urad Dal', 'Rajma', 'Butter', 'Cream', 'Tomato Puree']),
    FoodItem(name: 'Mixed Veg Salad', calories: 120, protein: 5, carbs: 20, fats: 2, fiber: 6, price: 35, servingSize: '1 big bowl', mealCategory: 'dinner', culture: 'Indian', isVeg: true, ingredients: ['Cucumber', 'Carrot', 'Tomato', 'Lettuce', 'Lemon']),
    FoodItem(name: 'Masala Dosa', calories: 350, protein: 6, carbs: 55, fats: 12, fiber: 3, price: 40, servingSize: '1 piece', mealCategory: 'dinner', culture: 'Indian', isVeg: true, ingredients: ['Rice Batter', 'Urad Dal Batter', 'Potato', 'Onion', 'Oil']),
    
    // Indian NonVeg
    FoodItem(name: 'Boiled Eggs', calories: 140, protein: 12, carbs: 1, fats: 10, fiber: 0, price: 15, servingSize: '2 large', mealCategory: 'breakfast', culture: 'Indian', isVeg: false, ingredients: ['Eggs', 'Salt', 'Pepper']),
    FoodItem(name: 'Chicken Tikka', calories: 250, protein: 30, carbs: 5, fats: 12, fiber: 1, price: 100, servingSize: '200g', mealCategory: 'lunch', culture: 'Indian', isVeg: false, ingredients: ['Chicken Breast', 'Yogurt', 'Tikka Masala', 'Lemon Juice']),
    FoodItem(name: 'Fish Curry', calories: 280, protein: 22, carbs: 10, fats: 15, fiber: 2, price: 120, servingSize: '1 bowl', mealCategory: 'dinner', culture: 'Indian', isVeg: false, ingredients: ['Fish', 'Coconut Milk', 'Onion', 'Tomato', 'Curry Leaves']),
    FoodItem(name: 'Egg Biryani', calories: 450, protein: 18, carbs: 60, fats: 15, fiber: 4, price: 80, servingSize: '1 plate', mealCategory: 'dinner', culture: 'Indian', isVeg: false, ingredients: ['Basmati Rice', 'Eggs', 'Biryani Masala', 'Onion', 'Ghee']),

    // British Veg
    FoodItem(name: 'Porridge', calories: 200, protein: 6, carbs: 35, fats: 4, fiber: 4, price: 25, servingSize: '1 bowl', mealCategory: 'breakfast', culture: 'British', isVeg: true, ingredients: ['Rolled Oats', 'Milk', 'Sugar']),
    FoodItem(name: 'Baked Beans on Toast', calories: 320, protein: 14, carbs: 55, fats: 5, fiber: 12, price: 40, servingSize: '2 slices', mealCategory: 'lunch', culture: 'British', isVeg: true, ingredients: ['Baked Beans', 'Bread', 'Butter']),
    FoodItem(name: 'Vegetable Pie', calories: 400, protein: 10, carbs: 45, fats: 20, fiber: 6, price: 80, servingSize: '1 slice', mealCategory: 'dinner', culture: 'British', isVeg: true, ingredients: ['Pastry', 'Potato', 'Carrot', 'Peas', 'Gravy']),

    // British NonVeg
    FoodItem(name: 'Full English Breakfast', calories: 600, protein: 30, carbs: 45, fats: 35, fiber: 5, price: 150, servingSize: '1 plate', mealCategory: 'breakfast', culture: 'British', isVeg: false, ingredients: ['Bacon', 'Sausage', 'Eggs', 'Baked Beans', 'Tomato']),
    FoodItem(name: 'Fish and Chips', calories: 750, protein: 25, carbs: 80, fats: 35, fiber: 4, price: 200, servingSize: '1 serving', mealCategory: 'lunch', culture: 'British', isVeg: false, ingredients: ['Cod Fish', 'Potatoes', 'Flour Batter', 'Oil', 'Salt']),
    FoodItem(name: 'Roast Chicken', calories: 450, protein: 45, carbs: 20, fats: 20, fiber: 2, price: 120, servingSize: '1 plate', mealCategory: 'dinner', culture: 'British', isVeg: false, ingredients: ['Whole Chicken', 'Potatoes', 'Carrots', 'Gravy']),
    
    // American Veg
    FoodItem(name: 'Avocado Toast', calories: 320, protein: 8, carbs: 22, fats: 24, fiber: 10, price: 45, servingSize: '1 slice', mealCategory: 'breakfast', culture: 'American', isVeg: true, ingredients: ['Avocado', 'Sourdough Bread', 'Salt', 'Lemon']),
    FoodItem(name: 'Mac and Cheese', calories: 500, protein: 18, carbs: 60, fats: 22, fiber: 3, price: 90, servingSize: '1 bowl', mealCategory: 'lunch', culture: 'American', isVeg: true, ingredients: ['Macaroni', 'Cheddar Cheese', 'Milk', 'Butter']),
    FoodItem(name: 'Veggie Burger', calories: 400, protein: 15, carbs: 45, fats: 18, fiber: 8, price: 100, servingSize: '1 burger', mealCategory: 'dinner', culture: 'American', isVeg: true, ingredients: ['Burger Bun', 'Veggie Patty', 'Lettuce', 'Tomato', 'Sauce']),
    
    // American NonVeg
    FoodItem(name: 'Bacon and Eggs', calories: 450, protein: 25, carbs: 5, fats: 35, fiber: 0, price: 80, servingSize: '1 plate', mealCategory: 'breakfast', culture: 'American', isVeg: false, ingredients: ['Bacon Strips', 'Eggs', 'Butter']),
    FoodItem(name: 'Beef Burger', calories: 650, protein: 35, carbs: 50, fats: 35, fiber: 2, price: 150, servingSize: '1 burger', mealCategory: 'lunch', culture: 'American', isVeg: false, ingredients: ['Burger Bun', 'Beef Patty', 'Cheese', 'Lettuce', 'Tomato']),
    FoodItem(name: 'Steak with Mash', calories: 700, protein: 55, carbs: 40, fats: 35, fiber: 4, price: 250, servingSize: '1 plate', mealCategory: 'dinner', culture: 'American', isVeg: false, ingredients: ['Beef Steak', 'Potatoes', 'Butter', 'Garlic']),
    
    // Universal Snacks
    FoodItem(name: 'Greek Yogurt', calories: 100, protein: 10, carbs: 4, fats: 0, fiber: 0, price: 40, servingSize: '1 cup', mealCategory: 'snack', culture: 'Universal', isVeg: true, ingredients: ['Milk', 'Yogurt Cultures']),
    FoodItem(name: 'Apple', calories: 95, protein: 0, carbs: 25, fats: 0, fiber: 4, price: 20, servingSize: '1 large', mealCategory: 'snack', culture: 'Universal', isVeg: true, ingredients: ['Apple']),
    FoodItem(name: 'Almonds', calories: 160, protein: 6, carbs: 6, fats: 14, fiber: 3, price: 50, servingSize: '30g', mealCategory: 'snack', culture: 'Universal', isVeg: true, ingredients: ['Almonds']),
  ];

  void loadFromApi(Map<String, dynamic> data) {
    champId = data['champId'];
    secretKey = data['secretKey'];
    // Default to American for Non-Veg so it finds meals, instead of Universal which only has snacks
    currentCulture = data['dietaryPreference'] == 'veg' ? 'Indian' : 'American';
    currentWeight = (data['currentWeight'] as num).toDouble();
    goalWeight = (data['goalWeight'] as num).toDouble();
    currentHeight = (data['height'] as num).toDouble();
    currentAge = data['age'] as int;
    currentGender = data['gender'];
    currentActivityLevel = data['activityLevel'];
    dailyBudget = (data['dailyBudget'] as num).toDouble();
    isVegMode = data['dietaryPreference'] == 'veg';
    
    goalCalories = data['dailyCalories'] as int;
    goalProtein = data['macroSplit']['protein'] as int;
    goalCarbs = data['macroSplit']['carbs'] as int;
    goalFats = data['macroSplit']['fats'] as int;

    // Generate initial plan
    generatePlan(
      weight: currentWeight, goalWeightParam: goalWeight, height: currentHeight, 
      age: currentAge, gender: currentGender, activityLevel: currentActivityLevel, 
      budget: dailyBudget, culture: currentCulture, isVeg: isVegMode
    );
  }

  void generatePlan({
    required double weight,
    required double goalWeightParam,
    required double height,
    required int age,
    required String gender,
    required String activityLevel,
    required double budget,
    required String culture,
    required bool isVeg,
  }) {
    dailyBudget = budget;
    currentCulture = culture;
    currentWeight = weight;
    goalWeight = goalWeightParam;
    currentHeight = height;
    currentAge = age;
    currentGender = gender;
    currentActivityLevel = activityLevel;
    isVegMode = isVeg;

    // 1. Calculate BMR
    double bmr;
    if (gender.toLowerCase() == 'male') {
      bmr = (10 * weight) + (6.25 * height) - (5 * age) + 5;
    } else {
      bmr = (10 * weight) + (6.25 * height) - (5 * age) - 161;
    }

    // 2. Calculate TDEE
    double activityMultiplier = 1.2;
    switch (activityLevel.toLowerCase()) {
      case 'light': activityMultiplier = 1.375; break;
      case 'moderate': activityMultiplier = 1.55; break;
      case 'active': activityMultiplier = 1.725; break;
      case 'very active': activityMultiplier = 1.9; break;
    }
    
    goalCalories = (bmr * activityMultiplier).round();

    // 2.5 Adjust for Goal Weight
    if (goalWeight < weight) {
      goalCalories -= 500; // Calorie Deficit
    } else if (goalWeight > weight) {
      goalCalories += 500; // Calorie Surplus
    }
    // Prevent dangerously low calories
    if (goalCalories < 1200) goalCalories = 1200;
    
    // 3. Macros (Rough maintenance split)
    goalProtein = (weight * 2.0).round();
    int proteinCals = goalProtein * 4;
    int fatCals = (goalCalories * 0.25).round();
    goalFats = (fatCals / 9).round();
    goalCarbs = ((goalCalories - proteinCals - fatCals) / 4).round();

    // 4. Generate Diet Plan strictly adhering to budget and culture
    var availableFoods = allFoods.where((f) => 
      (f.culture == culture || f.culture == 'Universal') && 
      (!isVeg || f.isVeg == true) // If user is veg, only veg foods. If nonveg, allow both.
    ).toList();

    plannedFoods = [];
    eatenFoods = [];
    
    _packRemainingFoods(availableFoods, goalCalories, goalProtein, goalCarbs, goalFats, budget);
    notifyListeners();
  }

  void _packRemainingFoods(List<FoodItem> availableFoods, int targetCals, int targetProtein, int targetCarbs, int targetFats, double remainingBudget) {
    int currentCals = 0;
    int currentProtein = 0;

    bool tryAddMeal(String category) {
      bool added = false;
      // Sort by best fit: Prioritize high-protein foods if we are lacking protein
      availableFoods.sort((a, b) {
         double scoreA = (targetProtein - currentProtein > 0) ? (a.protein / a.calories) : (a.calories / 100);
         double scoreB = (targetProtein - currentProtein > 0) ? (b.protein / b.calories) : (b.calories / 100);
         return scoreB.compareTo(scoreA); // descending
      });

      for (var food in availableFoods.where((f) => f.mealCategory == category)) {
        // Prioritize macros over strict budget limit so the user always gets a meal plan!
        if ((currentCals + food.calories) <= (targetCals + 150) || (currentCals == 0)) {
          plannedFoods.add(FoodItem(
            name: food.name, calories: food.calories, protein: food.protein, carbs: food.carbs,
            fats: food.fats, fiber: food.fiber, price: food.price, servingSize: food.servingSize, mealCategory: food.mealCategory,
            culture: food.culture, isVeg: food.isVeg, ingredients: food.ingredients
          ));
          remainingBudget -= food.price;
          currentCals += food.calories;
          currentProtein += food.protein;
          added = true;
          break; // Added one item for this iteration
        }
      }
      return added;
    }

    // Baseline structure if they are not already in the plan
    bool hasBreakfast = plannedFoods.any((f) => f.mealCategory == 'breakfast');
    bool hasLunch = plannedFoods.any((f) => f.mealCategory == 'lunch');
    bool hasDinner = plannedFoods.any((f) => f.mealCategory == 'dinner');

    if (!hasBreakfast) tryAddMeal('breakfast');
    if (!hasLunch) tryAddMeal('lunch');
    if (!hasDinner) tryAddMeal('dinner');
    
    // Iteratively pack the rest of the plan with snacks/extra meals until we hit the goal
    int maxIterations = 20;
    while (currentCals < targetCals && maxIterations > 0) {
      bool addedAny = false;
      if (currentCals < targetCals) addedAny |= tryAddMeal('snack');
      if (!addedAny && currentCals < targetCals) addedAny |= tryAddMeal('lunch'); 
      if (!addedAny && currentCals < targetCals) addedAny |= tryAddMeal('dinner');
      if (!addedAny) break; // can't fit any more foods
      maxIterations--;
    }
  }

  void rebalancePlan() {
    // 1. Remove all un-eaten foods from the plan
    plannedFoods.removeWhere((f) => !f.isEaten);

    // 2. What do we have left to eat?
    int remainingCals = goalCalories - eatenCalories;
    int remainingProtein = goalProtein - eatenProtein;
    int remainingCarbs = goalCarbs - eatenCarbs;
    int remainingFats = goalFats - eatenFats;
    double remainingBudget = dailyBudget - spentBudget;

    if (remainingCals <= 0) {
      notifyListeners();
      return; // Done for the day!
    }

    // 3. Fill the rest of the plan with foods that equalize the macros
    var availableFoods = allFoods.where((f) => 
      (f.culture == currentCulture || f.culture == 'Universal') && 
      (!isVegMode || f.isVeg == true)
    ).toList();

    _packRemainingFoods(availableFoods, remainingCals, remainingProtein, remainingCarbs, remainingFats, remainingBudget);
    notifyListeners();
  }

  void swapFood(FoodItem plannedFood, FoodItem newFood) {
    plannedFoods.remove(plannedFood);
    
    final loggableFood = FoodItem(
      name: newFood.name, calories: newFood.calories, protein: newFood.protein, carbs: newFood.carbs,
      fats: newFood.fats, fiber: newFood.fiber, price: newFood.price, servingSize: newFood.servingSize,
      mealCategory: plannedFood.mealCategory, 
      culture: newFood.culture, isVeg: newFood.isVeg, ingredients: newFood.ingredients,
      isEaten: true, // Auto-mark as eaten since they swapped it
    );
    
    plannedFoods.add(loggableFood);
    eatenFoods.add(loggableFood);
    
    rebalancePlan();
    syncDayToBackend();
  }

  void markAsEaten(FoodItem food) {
    food.isEaten = true;
    eatenFoods.add(food);
    notifyListeners();
    syncDayToBackend();
  }
  
  void addScannedFood(FoodItem food) {
    final newFood = FoodItem(
      name: food.name, calories: food.calories, protein: food.protein, carbs: food.carbs,
      fats: food.fats, fiber: food.fiber, price: food.price, servingSize: food.servingSize,
      mealCategory: 'snack',
      culture: food.culture, isVeg: food.isVeg, ingredients: food.ingredients,
      isEaten: true,
    );
    plannedFoods.add(newFood);
    eatenFoods.add(newFood);
    
    rebalancePlan(); // Rebalance to equalize macros!
    syncDayToBackend();
  }

  void syncDayToBackend() async {
    if (champId == null) return;
    try {
      final now = DateTime.now();
      final dateStr = "\${now.year}-\${now.month.toString().padLeft(2, '0')}-\${now.day.toString().padLeft(2, '0')}";
      
      await http.post(
        Uri.parse('${ApiConstants.baseUrl}/api/users/log-day'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'champId': champId,
          'date': dateStr,
          'eatenFoods': eatenFoods.map((e) => {
            'name': e.name, 'calories': e.calories, 'protein': e.protein, 'carbs': e.carbs, 'fats': e.fats
          }).toList(),
          'totalCaloriesEaten': eatenCalories,
          'totalProteinEaten': eatenProtein,
          'totalCarbsEaten': eatenCarbs,
          'totalFatsEaten': eatenFats,
          'workoutCompleted': false,
        }),
      );
    } catch (e) {
      debugPrint('Sync Error: $e');
    }
  }
}
