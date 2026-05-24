const logger = require('./logger');

// 1. Mappings (from dataset dataset example)
const meals = {
  breakfast: {
    balanced: [["Idli", "Sambar", "Chutney"], ["Dosa", "Chutney"], ["Upma", "Coconut chutney"]],
    weight_loss: [["Ragi dosa", "Sambar"], ["Vegetable upma"], ["Millet idli"]],
    weight_gain: [["Egg dosa", "Milk"], ["Pongal", "Vada"], ["Chapati", "Egg curry"]]
  },
  lunch: {
    balanced: [["Rice", "Sambar", "Poriyal", "Curd"], ["Rice", "Rasam", "Kootu"]],
    weight_loss: [["Millet rice", "Vegetable curry", "Buttermilk"], ["Brown rice", "Dal", "Vegetable salad"]],
    weight_gain: [["Rice", "Chicken curry", "Egg"], ["Rice", "Fish curry", "Curd"]]
  },
  dinner: {
    balanced: [["Dosa", "Chutney"], ["Chapati", "Vegetable curry"]],
    weight_loss: [["Ragi dosa", "Vegetable soup"], ["Chapati", "Dal"]],
    weight_gain: [["Chapati", "Paneer curry"], ["Egg dosa", "Milk"]]
  },
  snacks: {
    balanced: [["Sundal"], ["Roasted peanuts"], ["Fruit salad"]],
    weight_loss: [["Sprouts salad"], ["Buttermilk"], ["Boiled channa"]],
    weight_gain: [["Banana", "Peanut chikki"], ["Dates", "Milk"]]
  }
};

const exerciseOptions = {
  light: ["Walking", "Yoga", "Stretching"],
  moderate: ["Jogging", "Cycling", "Skipping"],
  intense: ["Running", "Gym workout", "Weight training"]
};

// 2. Pure JS Decision Logic (Deterministic Classification)
function getDietType(goal, bmi, diabetes) {
  if (goal === 1 || bmi > 27 || diabetes) return "weight_loss";
  if (goal === 2 || bmi < 19) return "weight_gain";
  return "balanced";
}

function getExerciseType(age, bmi) {
  if (age > 50 || bmi > 30) return "light";
  if (bmi > 25) return "moderate";
  return "intense";
}

function randomChoice(arr) {
  return arr[Math.floor(Math.random() * arr.length)];
}

class LocalHealthPredictor {
  /**
   * Predict diet and exercise for a user profile using local decision model
   * @param {Object} profile 
   */
  predict(profile) {
    try {
      const { age = 30, bmi = 22, goal = 0, diabetes = false, bp = false } = profile;
      
      const isDiabetes = (diabetes === 1 || diabetes === true || diabetes === 'true');
      const goalNum = Number(goal) || 0; // 0: maintained, 1: weight loss, 2: weight gain

      // 1. Run Classification Logic
      const dietType = getDietType(goalNum, bmi, isDiabetes);
      const exerciseType = getExerciseType(age, bmi);

      // 2. Map Types to Foods & Workouts
      const output = {
        prediction: {
          dietType: dietType,
          exerciseType: exerciseType,
          basis: {
            age,
            bmi,
            goal: goalNum,
            diabetes: isDiabetes
          }
        },
        meals: {
          breakfast: randomChoice(meals.breakfast[dietType]),
          lunch: randomChoice(meals.lunch[dietType]),
          dinner: randomChoice(meals.dinner[dietType]),
          snacks: randomChoice(meals.snacks[dietType])
        },
        workouts: randomChoice(exerciseOptions[exerciseType])
      };

      logger.info('LocalHealthPredictor: Deterministic prediction generated', { dietType, exerciseType });
      return output;

    } catch (error) {
      logger.error('LocalHealthPredictor Error:', { message: error.message });
      return { error: error.message };
    }
  }
}

module.exports = new LocalHealthPredictor();
