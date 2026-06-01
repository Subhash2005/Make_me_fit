const mongoose = require('mongoose');

const FoodSchema = new mongoose.Schema(
  {
    name: { type: String, required: true },
    type: { type: String, enum: ['veg', 'nonVeg'], required: true },
    calories: { type: Number, required: true }, // per 100g or serving
    protein: { type: Number, required: true },
    carbs: { type: Number, required: true },
    fats: { type: Number, required: true },
    price: { type: Number, required: true }, // price per serving in INR
    servingSize: { type: String, required: true }, // e.g. "100g", "1 piece"
    mealCategory: { type: String, enum: ['breakfast', 'lunch', 'dinner', 'snack'] }
  },
  { timestamps: true }
);

module.exports = mongoose.model('Food', FoodSchema);
