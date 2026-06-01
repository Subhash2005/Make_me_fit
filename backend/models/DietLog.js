const mongoose = require('mongoose');

const DietLogSchema = new mongoose.Schema(
  {
    champId: {
      type: String,
      required: true,
    },
    date: {
      type: String, // Format: YYYY-MM-DD
      required: true,
    },
    eatenFoods: [
      {
        name: String,
        calories: Number,
        protein: Number,
        carbs: Number,
        fats: Number,
      }
    ],
    totalCaloriesEaten: {
      type: Number,
      default: 0,
    },
    totalProteinEaten: {
      type: Number,
      default: 0,
    },
    totalCarbsEaten: {
      type: Number,
      default: 0,
    },
    totalFatsEaten: {
      type: Number,
      default: 0,
    },
    workoutCompleted: {
      type: Boolean,
      default: false,
    },
  },
  {
    timestamps: true,
  }
);

// Ensure a user can only have one log per day
DietLogSchema.index({ champId: 1, date: 1 }, { unique: true });

module.exports = mongoose.model('DietLog', DietLogSchema);
