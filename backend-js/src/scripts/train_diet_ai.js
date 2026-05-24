const brain = require('brain.js');
const fs = require('fs');
const path = require('path');

// 1. Data Schema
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

// 2. Business Logic (for data generation)
function randomChoice(arr) {
  return arr[Math.floor(Math.random() * arr.length)];
}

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

// 3. Generate dataset
function generateDataset(size = 500) { // Increased size for better model training
  const dataset = [];
  for (let i = 0; i < size; i++) {
    const age = Math.floor(Math.random() * 50) + 18;
    const bmi = +(Math.random() * 15 + 18).toFixed(1);
    const goal = Math.floor(Math.random() * 3); // 0: general, 1: loss, 2: gain
    const diabetes = Math.random() > 0.7 ? 1 : 0;
    const bp = Math.random() > 0.7 ? 1 : 0;
    const activity = Math.floor(Math.random() * 3); // 0,1,2

    const dietType = getDietType(goal, bmi, diabetes);
    const exerciseType = getExerciseType(age, bmi);

    dataset.push({ age, bmi, goal, diabetes, bp, activity, dietType, exerciseType });
  }
  return dataset;
}

// 4. Main Training Routine
async function trainModel() {
  const size = 1000; // Large dataset makes training deterministic + accurate
  console.log(`Generating dataset containing ${size} samples...`);
  const data = generateDataset(size);

  const net = new brain.NeuralNetwork({
    hiddenLayers: [4] // Simple architecture
  });

  // Normalize inputs between 0 and 1
  const trainingData = data.map(item => ({
    input: {
      age: item.age / 100, // max expected age ~100
      bmi: item.bmi / 50,  // max expected bmi ~50
      goal: item.goal / 2, // discrete 0,1,2 -> 0.0, 0.5, 1.0
      diabetes: item.diabetes,
      bp: item.bp,
      activity: item.activity / 2
    },
    output: {
      [`diet_${item.dietType}`]: 1,
      [`exe_${item.exerciseType}`]: 1
    }
  }));

  console.log('Training Neural Network...');
  const stats = net.train(trainingData, {
    iterations: 2000,
    errorThresh: 0.005,
    log: true,
    logPeriod: 500
  });

  console.log('Training finished:', stats);

  // Save weights
  const modelDir = path.join(__dirname, '..', 'models');
  if (!fs.existsSync(modelDir)) {
      fs.mkdirSync(modelDir, { recursive: true });
  }
  
  const weightsPath = path.join(modelDir, 'diet_model_weights.json');
  fs.writeFileSync(weightsPath, JSON.stringify(net.toJSON(), null, 2));
  console.log(`Model weights saved to ${weightsPath}`);

  // Save Supporting mapping Data alongside weights
  const mapPath = path.join(modelDir, 'diet_food_mappings.json');
  fs.writeFileSync(mapPath, JSON.stringify({ meals, exerciseOptions }, null, 2));
  console.log(`Supporting configuration saved to ${mapPath}`);
}

trainModel().catch(console.error);
