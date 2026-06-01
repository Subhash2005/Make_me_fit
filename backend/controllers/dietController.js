const Food = require('../models/Food');
const User = require('../models/User');

// Helper to seed some initial dummy foods if DB is empty
const seedFoodsIfEmpty = async () => {
  const count = await Food.countDocuments();
  if (count === 0) {
    await Food.insertMany([
      { name: 'Oats with Banana', type: 'veg', calories: 250, protein: 8, carbs: 45, fats: 4, price: 20, servingSize: '1 bowl', mealCategory: 'breakfast' },
      { name: 'Boiled Eggs', type: 'nonVeg', calories: 140, protein: 12, carbs: 1, fats: 10, price: 15, servingSize: '2 large', mealCategory: 'breakfast' },
      { name: 'Paneer Bhurji', type: 'veg', calories: 320, protein: 18, carbs: 10, fats: 22, price: 60, servingSize: '150g', mealCategory: 'breakfast' },
      { name: 'Chicken Breast', type: 'nonVeg', calories: 165, protein: 31, carbs: 0, fats: 3.6, price: 80, servingSize: '100g', mealCategory: 'lunch' },
      { name: 'Soya Chunks Curry', type: 'veg', calories: 220, protein: 25, carbs: 20, fats: 5, price: 30, servingSize: '1 bowl', mealCategory: 'lunch' },
      { name: 'Brown Rice & Dal', type: 'veg', calories: 350, protein: 15, carbs: 65, fats: 5, price: 40, servingSize: '1 plate', mealCategory: 'lunch' },
      { name: 'Greek Yogurt', type: 'veg', calories: 100, protein: 10, carbs: 4, fats: 0, price: 40, servingSize: '1 cup', mealCategory: 'snack' },
      { name: 'Grilled Fish', type: 'nonVeg', calories: 200, protein: 25, carbs: 0, fats: 10, price: 120, servingSize: '150g', mealCategory: 'dinner' },
      { name: 'Mixed Veg Salad', type: 'veg', calories: 120, protein: 5, carbs: 20, fats: 2, price: 35, servingSize: '1 big bowl', mealCategory: 'dinner' },
      { name: 'Tofu Stir Fry', type: 'veg', calories: 210, protein: 18, carbs: 10, fats: 12, price: 55, servingSize: '150g', mealCategory: 'dinner' },
    ]);
  }
};

// @desc    Generate a budget-based daily diet plan
// @route   GET /api/diet/generate/:uid
const generateDietPlan = async (req, res) => {
  try {
    await seedFoodsIfEmpty();
    
    const user = await User.findOne({ firebaseUid: req.params.uid });
    if (!user) return res.status(404).json({ message: 'User not found' });

    // Ensure we respect veg/non-veg preference
    const foodQuery = user.dietaryPreference === 'veg' ? { type: 'veg' } : {};
    const availableFoods = await Food.find(foodQuery);

    // Simple Budget Optimizer Logic:
    // Sort foods by cheapest protein per rupee (since protein is usually the most expensive macro)
    const sortedFoods = availableFoods.sort((a, b) => {
      const aValue = a.protein / a.price;
      const bValue = b.protein / b.price;
      return bValue - aValue; // Descending order
    });

    // In a real app, this would use a knapsack algorithm/linear programming.
    // Here we will just pick a balanced mix within budget.
    let remainingBudget = user.dailyBudget || 300;
    let selectedPlan = {
      breakfast: [],
      lunch: [],
      dinner: [],
      snacks: [],
      totalCost: 0,
      totalCalories: 0,
      totalProtein: 0,
      totalCarbs: 0,
      totalFats: 0,
    };

    const addFoodToMeal = (food, mealList) => {
      if (remainingBudget >= food.price) {
        mealList.push(food);
        remainingBudget -= food.price;
        selectedPlan.totalCost += food.price;
        selectedPlan.totalCalories += food.calories;
        selectedPlan.totalProtein += food.protein;
        selectedPlan.totalCarbs += food.carbs;
        selectedPlan.totalFats += food.fats;
      }
    };

    // Try to fulfill meals
    sortedFoods.forEach(food => {
      if (food.mealCategory === 'breakfast') addFoodToMeal(food, selectedPlan.breakfast);
      else if (food.mealCategory === 'lunch') addFoodToMeal(food, selectedPlan.lunch);
      else if (food.mealCategory === 'dinner') addFoodToMeal(food, selectedPlan.dinner);
      else addFoodToMeal(food, selectedPlan.snacks);
    });

    res.json(selectedPlan);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server Error' });
  }
};

// @desc    Mock AI Food Scanner Endpoint
// @route   POST /api/diet/scan
const scanFoodImage = async (req, res) => {
  try {
    // In production, this would send req.file (image) to a Python service
    // For now, we mock the YOLOv11/ViT detection
    
    // Randomly select a known food from DB to simulate scanning
    await seedFoodsIfEmpty();
    const foods = await Food.find();
    const randomFood = foods[Math.floor(Math.random() * foods.length)];
    
    // Simulate AI processing delay
    setTimeout(() => {
      res.json({
        success: true,
        detectedFood: randomFood.name,
        confidence: 0.95,
        nutrition: {
          calories: randomFood.calories,
          protein: randomFood.protein,
          carbs: randomFood.carbs,
          fats: randomFood.fats,
          servingSize: randomFood.servingSize
        }
      });
    }, 1500);
    
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server Error' });
  }
};

module.exports = {
  generateDietPlan,
  scanFoodImage
};
