const mongoose = require('mongoose');

const UserSchema = new mongoose.Schema(
  {
    champId: {
      type: String,
      required: true,
      unique: true,
    },
    secretKey: {
      type: String,
      required: true,
    },
    name: {
      type: String,
      required: true,
    },
    age: Number,
    gender: String,
    height: Number, // in cm
    currentWeight: Number, // in kg
    goalWeight: Number,
    activityLevel: String,
    dietaryPreference: {
      type: String,
      enum: ['veg', 'nonVeg'],
      default: 'veg',
    },
    dailyBudget: Number,
    // Automatically calculated fields
    bmi: Number,
    bmr: Number,
    tdee: Number,
    dailyCalories: Number,
    macroSplit: {
      protein: Number,
      carbs: Number,
      fats: Number,
    },
  },
  {
    timestamps: true,
  }
);

module.exports = mongoose.model('User', UserSchema);
