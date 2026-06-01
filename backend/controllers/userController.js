const User = require('../models/User');
const DietLog = require('../models/DietLog');

// Generate random string
const generateRandomString = (length) => {
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  let result = '';
  for (let i = 0; i < length; i++) {
    result += chars.charAt(Math.floor(Math.random() * chars.length));
  }
  return result;
};

const calculateNutrition = (weight, height, age, gender, activityLevel, goalWeight) => {
  const heightInMeters = height / 100;
  const bmi = parseFloat((weight / (heightInMeters * heightInMeters)).toFixed(1));

  let bmr;
  if (gender.toLowerCase() === 'male') {
    bmr = (10 * weight) + (6.25 * height) - (5 * age) + 5;
  } else {
    bmr = (10 * weight) + (6.25 * height) - (5 * age) - 161;
  }

  let activityMultiplier = 1.2;
  switch (activityLevel.toLowerCase()) {
    case 'light': activityMultiplier = 1.375; break;
    case 'moderate': activityMultiplier = 1.55; break;
    case 'active': activityMultiplier = 1.725; break;
    case 'very active': activityMultiplier = 1.9; break;
  }
  
  let dailyCalories = Math.round(bmr * activityMultiplier);
  if (goalWeight < weight) dailyCalories -= 500;
  else if (goalWeight > weight) dailyCalories += 500;
  if (dailyCalories < 1200) dailyCalories = 1200;

  const protein = Math.round(weight * 2.0); 
  const proteinCals = protein * 4;
  const fatCals = dailyCalories * 0.25;
  const fats = Math.round(fatCals / 9);
  const carbCals = dailyCalories - proteinCals - fatCals;
  const carbs = Math.round(carbCals / 4);

  return { bmi, bmr: Math.round(bmr), tdee: dailyCalories, dailyCalories, macroSplit: { protein, carbs, fats } };
};

const registerUser = async (req, res) => {
  try {
    const { 
      name, age, gender, height, currentWeight, 
      goalWeight, activityLevel, dietaryPreference, dailyBudget 
    } = req.body;

    const champId = 'CHAMP-' + generateRandomString(6);
    const secretKey = generateRandomString(8);
    const stats = calculateNutrition(currentWeight, height, age, gender, activityLevel, goalWeight);

    const user = await User.create({
      champId, secretKey, name, age, gender, height, currentWeight, 
      goalWeight, activityLevel, dietaryPreference, dailyBudget,
      ...stats
    });

    res.status(201).json(user);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server Error' });
  }
};

const loginUser = async (req, res) => {
  try {
    const { champId, secretKey } = req.body;
    const user = await User.findOne({ champId, secretKey });
    
    if (!user) {
      return res.status(401).json({ message: 'Invalid Champ ID or Secret Key' });
    }
    res.json(user);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server Error' });
  }
};

const logDay = async (req, res) => {
  try {
    const { champId, date, eatenFoods, totalCaloriesEaten, totalProteinEaten, totalCarbsEaten, totalFatsEaten, workoutCompleted } = req.body;
    
    let log = await DietLog.findOne({ champId, date });
    if (log) {
      log.eatenFoods = eatenFoods;
      log.totalCaloriesEaten = totalCaloriesEaten;
      log.totalProteinEaten = totalProteinEaten;
      log.totalCarbsEaten = totalCarbsEaten;
      log.totalFatsEaten = totalFatsEaten;
      log.workoutCompleted = workoutCompleted;
      await log.save();
    } else {
      log = await DietLog.create({
        champId, date, eatenFoods, totalCaloriesEaten, totalProteinEaten, totalCarbsEaten, totalFatsEaten, workoutCompleted
      });
    }
    res.json(log);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server Error' });
  }
};

const getAnalytics = async (req, res) => {
  try {
    const { champId } = req.params;
    const logs = await DietLog.find({ champId }).sort({ date: -1 }).limit(7);
    res.json(logs);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server Error' });
  }
};

module.exports = {
  registerUser,
  loginUser,
  logDay,
  getAnalytics,
};
