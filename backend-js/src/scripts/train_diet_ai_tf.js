const tf = require('@tensorflow/tfjs');
const fs = require('fs');
const path = require('path');

// 1. Data Schema (Mappings from user response)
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

// 2. Logic (Deterministic Generation)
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

function generateDataset(size = 1000) {
  const dataset = [];
  for (let i = 0; i < size; i++) {
    const age = Math.floor(Math.random() * 50) + 18;
    const bmi = +(Math.random() * 15 + 18).toFixed(1);
    const goal = Math.floor(Math.random() * 3);
    const diabetes = Math.random() > 0.7 ? 1 : 0;
    const bp = Math.random() > 0.7 ? 1 : 0;
    const activity = Math.floor(Math.random() * 3);

    const dietType = getDietType(goal, bmi, diabetes);
    const exerciseType = getExerciseType(age, bmi);

    dataset.push({ age, bmi, goal, diabetes, bp, activity, dietType, exerciseType });
  }
  return dataset;
}

// 3. Train Routine
async function trainModel() {
  const size = 2000;
  console.log(`Generating dataset of size ${size}...`);
  const data = generateDataset(size);

  // Normalize Inputs
  const inputs = data.map(item => [
    item.age / 100,
    item.bmi / 50,
    item.goal / 2,
    item.diabetes,
    item.bp,
    item.activity / 2
  ]);

  // One-Hot Logic or Sigmoid outputs for classification
  // Indices: 0: diet_balanced, 1: diet_weight_loss, 2: diet_weight_gain, 3: exe_light, 4: exe_moderate, 5: exe_intense
  const outputs = data.map(item => {
    const out = [0, 0, 0, 0, 0, 0];
    if (item.dietType === 'balanced') out[0] = 1;
    else if (item.dietType === 'weight_loss') out[1] = 1;
    else if (item.dietType === 'weight_gain') out[2] = 1;

    if (item.exerciseType === 'light') out[3] = 1;
    else if (item.exerciseType === 'moderate') out[4] = 1;
    else if (item.exerciseType === 'intense') out[5] = 1;

    return out;
  });

  const xs = tf.tensor2d(inputs, [size, 6]);
  const ys = tf.tensor2d(outputs, [size, 6]);

  console.log('Building Neural Network...');
  const model = tf.sequential();
  model.add(tf.layers.dense({ units: 12, activation: 'relu', inputShape: [6] }));
  model.add(tf.layers.dense({ units: 8, activation: 'relu' }));
  model.add(tf.layers.dense({ units: 6, activation: 'sigmoid' })); // Independent binary probabilities

  model.compile({
    optimizer: 'adam',
    loss: 'binaryCrossentropy',
    metrics: ['accuracy']
  });

  console.log('Training Model with TensorFlow...');
  await model.fit(xs, ys, {
    epochs: 150,
    batchSize: 32,
    callbacks: {
      onEpochEnd: (epoch, logs) => {
        if (epoch % 50 === 0) console.log(`Epoch ${epoch}: loss = ${logs.loss.toFixed(4)}, acc = ${logs.acc.toFixed(4)}`);
      }
    }
  });

  const modelDir = path.join(__dirname, '..', 'models', 'diet_model');
  const weightsPath = `file://${modelDir}`;

  if (!fs.existsSync(modelDir)) {
    fs.mkdirSync(modelDir, { recursive: true });
  }

  console.log(`Saving model to ${modelDir}...`);
  await model.save(weightsPath);
  console.log('Model saved successfully!');

  // Save support maps
  const mapPath = path.join(__dirname, '..', 'models', 'diet_food_mappings.json');
  fs.writeFileSync(mapPath, JSON.stringify({ meals, exerciseOptions }, null, 2));
  console.log(`Supporting configuration saved to ${mapPath}`);
}

trainModel().catch(console.error);
