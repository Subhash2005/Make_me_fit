void main() {
  List<Map<String, dynamic>> availableFoods = [
    {'name': 'Oats with Banana', 'culture': 'Indian', 'isVeg': true, 'mealCategory': 'breakfast', 'price': 20.0, 'calories': 250, 'protein': 8},
    {'name': 'Paneer Bhurji', 'culture': 'Indian', 'isVeg': true, 'mealCategory': 'breakfast', 'price': 60.0, 'calories': 320, 'protein': 18},
    {'name': 'Greek Yogurt', 'culture': 'Universal', 'isVeg': true, 'mealCategory': 'snack', 'price': 40.0, 'calories': 100, 'protein': 10},
  ];

  print(availableFoods.length);

  int targetCals = 2484;
  int targetProtein = 190;
  double remainingBudget = 200.0;
  int currentCals = 0;
  int currentProtein = 0;
  List<String> plannedFoods = [];

  bool tryAddMeal(String category) {
    bool added = false;
    availableFoods.sort((a, b) {
        double scoreA = (targetProtein - currentProtein > 0) ? (a['protein'] / a['calories']) : (a['calories'] / 100.0);
        double scoreB = (targetProtein - currentProtein > 0) ? (b['protein'] / b['calories']) : (b['calories'] / 100.0);
        return scoreB.compareTo(scoreA); // descending
    });

    for (var food in availableFoods.where((f) => f['mealCategory'] == category)) {
      if (food['price'] <= remainingBudget && (currentCals + food['calories']) <= (targetCals + 150)) {
        plannedFoods.add(food['name']);
        remainingBudget -= food['price'];
        currentCals += food['calories'] as int;
        currentProtein += food['protein'] as int;
        added = true;
        break; // Added one item for this iteration
      }
    }
    return added;
  }

  tryAddMeal('breakfast');
  
  print(plannedFoods.length);
  print(plannedFoods);
}
