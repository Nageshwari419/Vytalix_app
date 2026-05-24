const { ObjectId } = require('mongodb');
const aiService = require('./AIService');
const logger = require('./logger');

class HealthPlanGenerator {
  /**
   * @param {Object} db - MongoDB database instance
   * @param {ObjectId|String} userId - User identifier
   * @param {String} userType - 'youngster' or 'elder/pregnant woman'
   * @param {String} language - Preferred language (en/ta)
   */
  constructor(db, userId, userType = 'youngster', language = 'en', targetDate = null) {
    this.db = db;
    this.userId = typeof userId === 'string' ? new ObjectId(userId) : userId;
    this.userType = userType;
    this.language = language;
    this.userProfileData = null;
    this.targetDate = targetDate;
  }

  async generateAll() {
    try {
      this.userProfileData = await this.getCompleteProfile();
      
      // Attempt AI generation
      const aiPlan = await aiService.generateHealthPlan(this.userProfileData, this.language);
      
      if (aiPlan) {
        await this.saveGeneratedPlan(aiPlan);
        logger.info('Personalized health plan generated via AI', { userId: this.userId });
        return aiPlan;
      } else {
        // Fallback to static generation if AI fails
        await this.generateFallbackPlan();
        logger.warn('AI Generation failed, used fallback plan', { userId: this.userId });
        return { message: 'Used fallback plan' };
      }
    } catch (error) {
      logger.error('HealthPlanGenerator: Migration Error', { userId: this.userId, error: error.message });
      throw error;
    }
  }

  async getCompleteProfile() {
    const user = await this.db.collection('users').findOne({ _id: this.userId });
    const healthProfile = await this.db.collection('user_health_profiles').findOne({ userId: this.userId });
    
    return {
      ...(user || {}),
      ...(healthProfile || {}),
      userType: this.userType // Ensure current userType is used
    };
  }

  async saveGeneratedPlan(plan) {
    const now = new Date();
    const todayStr = this.targetDate || now.toISOString().split('T')[0];

    // Clear existing plans for today (and items without a date) to prevent duplicates and allow "refresh"
    await Promise.all([
      this.db.collection('diets').deleteMany({ user_id: this.userId, $or: [{ date: todayStr }, { date: { $exists: false } }, { date: "" }, { date: null }] }),
      this.db.collection('exercises').deleteMany({ user_id: this.userId, $or: [{ date: todayStr }, { date: { $exists: false } }, { date: "" }, { date: null }] }),
      this.db.collection('medicines').deleteMany({ user_id: this.userId, $or: [{ reminder_date: todayStr }, { reminder_date: { $exists: false } }, { reminder_date: "" }, { reminder_date: null }] }),
      this.db.collection('hospital_visits').deleteMany({ user_id: this.userId, $or: [{ visit_date: todayStr }, { visit_date: { $exists: false } }, { visit_date: "" }, { visit_date: null }] })
    ]);

    // 1. Save Diets
    if (plan.diet && plan.diet.length > 0) {
      const diets = plan.diet.map(item => ({
        user_id: this.userId,
        meal_type: item.meal_type,
        plan_title: item.plan_title,
        food_items: item.food_items,
        meal_time: item.meal_time,
        calories: Number(item.calories) || 0,
        protein: item.protein || '0g',
        completed: false,
        date: todayStr,
        createdAt: now
      }));
      await this.db.collection('diets').insertMany(diets);
    }

    // 2. Save Exercises
    if (plan.exercises && plan.exercises.length > 0) {
      const exercises = plan.exercises.map(item => ({
        user_id: this.userId,
        exercise_name: item.exercise_name,
        description: item.description || '',
        duration: item.duration,
        intensity: item.intensity || 'Moderate',
        calories: Number(item.calories) || 0,
        video_url: item.video_url || '',
        exercise_time: item.exercise_time,
        completed: false,
        date: todayStr,
        createdAt: now
      }));
      await this.db.collection('exercises').insertMany(exercises);
    }

    // 3. Save Medicines
    if (plan.medicines && plan.medicines.length > 0) {
      const medicines = plan.medicines.map(item => ({
        user_id: this.userId,
        medicine_name: item.medicine_name,
        dosage: item.dosage,
        reminder_time: item.reminder_time,
        reminder_date: todayStr,
        completed: false,
        createdAt: now
      }));
      await this.db.collection('medicines').insertMany(medicines);
    }

    // 4. Save Hospital Visits
    if (plan.hospital_visits && plan.hospital_visits.length > 0) {
      const visits = plan.hospital_visits.map(item => ({
        user_id: this.userId,
        hospital_name: item.hospital_name,
        visit_date: item.visit_date,
        visit_time: item.visit_time,
        reason: item.reason,
        status: 'Scheduled',
        createdAt: now
      }));
      await this.db.collection('hospital_visits').insertMany(visits);
    }
  }

  async generateFallbackPlan() {
    const now = new Date();
    const todayStr = this.targetDate || now.toISOString().split('T')[0];
    const profile = await this.getCompleteProfile();
    const stateValue = (profile.state || '').toString().toLowerCase();
    
    // Regional Classification (Inspired by user example)
    const southIndianStates = ['tamil nadu', 'kerala', 'karnataka', 'andhra pradesh', 'telangana', 'puducherry', 'tn'];
    const isSouthIndian = southIndianStates.some(s => stateValue.includes(s));
    
    const location = profile.state || profile.country || 'Region';
    const typeLabel = this.userType === 'pregnant' ? 'Pregnancy-safe' : 'Healthy';
    
    // Day variations for South Indian dishes
    const variants = [
      { breakfast: "Soft Idli (2) with Mild Lentil Sambar and Coconut Chutney", lunch: "Steamed Rice, Sambar, and Spinach Poriyal", dinner: "Crisp Dosa with Tomato Chutney" },
      { breakfast: "Ven Pongal with ghee and coconut chutney", lunch: "Lemon Rice with appalam and simple kootu", dinner: "Chapathi (2) with Mixed Vegetable Kurma" },
      { breakfast: "Rava Upma with mild chutney", lunch: "Curd Rice with pickle and green salad", dinner: "Adai (Lentil Crepe) with Aviyal (vegetable stew)" },
      { breakfast: "Paniyaram (Savory) with Onion-Tomato Chutney", lunch: "Millet (Kambu) Rice with Keerai Kootu and Banana Stem Poriyal", dinner: "Idiyappam with mild Vegetable Stew" },
      { breakfast: "Ragi Dosa with Poondu (Garlic) Chutney", lunch: "Bisibelebath with Kosambari (Moong dal salad) and raitha", dinner: "Broken Wheat (Samba Godhumai) Upma with peas and carrots" },
      { breakfast: "Kambu Koozh with buttermilk and small onions", lunch: "Tamarind Rice with Boiled Peanut Salad and Cabbage Poriyal", dinner: "Wheat Dosa with Tomato Thokku" }
    ];
    
    const day = now.getDay(); // 0 (Sun) - 6 (Sat)
    const v = variants[Math.floor(Math.random() * variants.length)];

    let dietOptions = [];

    if (this.userType === 'pregnant') {
      dietOptions = [
        [ // Pregnant Option A
          { user_id: this.userId, meal_type: 'Breakfast', plan_title: 'Iron-Rich/Regional Morning', food_items: isSouthIndian ? `${v.breakfast}` : 'Spinach and Mushroom Omelette with Whole Wheat Toast', meal_time: '08:00:00', date: todayStr, calories: 320, protein: '15g' },
          { user_id: this.userId, meal_type: 'Breakfast', plan_title: 'Hydration Boost', food_items: 'Orange juice or Coconut water for absorption', meal_time: '08:30:00', date: todayStr, calories: 120, protein: '1g' },
          { user_id: this.userId, meal_type: 'Lunch', plan_title: 'High Protein Lentils', food_items: isSouthIndian ? `${v.lunch}` : 'Dal Palak (Lentils with Spinach) with brown rice', meal_time: '13:00:00', date: todayStr, calories: 420, protein: '14g' },
          { user_id: this.userId, meal_type: 'Snacks', plan_title: 'Calcium/Energy Snack', food_items: isSouthIndian ? 'Boiled Groundnuts or Warm Milk' : 'Yogurt with mixed berries and walnuts', meal_time: '17:00:00', date: todayStr, calories: 180, protein: '8g' },
          { user_id: this.userId, meal_type: 'Supper(Dinner)', plan_title: 'Digestible Supper', food_items: isSouthIndian ? `${v.dinner}` : 'Steamed Fish or Tofu layout with steamed veggies', meal_time: '20:00:00', date: todayStr, calories: 290, protein: '18g' }
        ]
      ];
    } else if (this.userType === 'elder') {
      dietOptions = [
        [ // Elder Option A
          { user_id: this.userId, meal_type: 'Breakfast', plan_title: 'Soft Regional Start', food_items: isSouthIndian ? `Soft ${v.breakfast}` : 'Idli (2) with Mild Lentil Sambar', meal_time: '08:00:00', date: todayStr, calories: 200, protein: '6g' },
          { user_id: this.userId, meal_type: 'Lunch', plan_title: 'Easy Digest Meal', food_items: isSouthIndian ? `Soft ${v.lunch}` : 'Mashed Rice with Curd and soft-cooked carrots', meal_time: '12:30:00', date: todayStr, calories: 280, protein: '8g' },
          { user_id: this.userId, meal_type: 'Snacks', plan_title: 'Nutritious Fluid', food_items: isSouthIndian ? 'Warm milk with turmeric or steward apple' : 'Vegetable Soup (tomato/carrot) - Warm', meal_time: '17:00:00', date: todayStr, calories: 90, protein: '2g' },
          { user_id: this.userId, meal_type: 'Supper(Dinner)', plan_title: 'Comfort Grain Supper', food_items: isSouthIndian ? `${v.dinner}` : 'Oats porridge with milk (no sugar)', meal_time: '19:30:00', date: todayStr, calories: 240, protein: '9g' }
        ]
      ];
    } else if (this.userType === 'doctor') {
      dietOptions = [
        [ // Doctor Option A
          { user_id: this.userId, meal_type: 'Breakfast', plan_title: 'Light Healthy Morning', food_items: isSouthIndian ? 'Sprout salad with lemon and green tea' : 'Vegetable Oats porridge with flax seeds', meal_time: '08:00:00', date: todayStr, calories: 250, protein: '8g' },
          { user_id: this.userId, meal_type: 'Lunch', plan_title: 'Lean Green Diet', food_items: isSouthIndian ? 'Millet Rice with Keerai Kootu (spinach) and cucumber salad' : 'Brown rice with Dal and boiled green veggies (broccoli/spinach)', meal_time: '13:00:00', date: todayStr, calories: 350, protein: '12g' },
          { user_id: this.userId, meal_type: 'Snacks', plan_title: 'Hydration Snack', food_items: isSouthIndian ? 'Buttermilk with curry leaves or clear fruit bowl' : 'Green Tea with handful of almonds or greek yogurt', meal_time: '17:00:00', date: todayStr, calories: 120, protein: '5g' },
          { user_id: this.userId, meal_type: 'Supper(Dinner)', plan_title: 'Light Digestible Supper', food_items: isSouthIndian ? 'Idiyappam with mild vegetable stew' : 'Clear vegetable soup with 1 multigrain chapathi/toast', meal_time: '20:00:00', date: todayStr, calories: 200, protein: '6g' }
        ]
      ];
    } else { // Youngster
      dietOptions = [
        [ // Youngster Option A
          { user_id: this.userId, meal_type: 'Breakfast', plan_title: 'Energy Fuel Morning', food_items: isSouthIndian ? `${v.breakfast} with Sambar` : 'Peanut Butter Toast with banana and 2 boiled eggs', meal_time: '08:00:00', date: todayStr, calories: 450, protein: '20g' },
          { user_id: this.userId, meal_type: 'Lunch', plan_title: 'Power Protein Lunch', food_items: isSouthIndian ? `${v.lunch}` : 'Grilled Chicken or Paneer with brown rice and broccoli', meal_time: '13:00:00', date: todayStr, calories: 550, protein: '30g' },
          { user_id: this.userId, meal_type: 'Snacks', plan_title: 'Workout Fuel', food_items: isSouthIndian ? 'Warm health mix or Fruit salad' : 'Fruit smoothie with scoop of protein/whey', meal_time: '17:30:00', date: todayStr, calories: 280, protein: '15g' },
          { user_id: this.userId, meal_type: 'Supper(Dinner)', plan_title: 'Muscle Recovery Supper', food_items: isSouthIndian ? `${v.dinner}` : 'Whole wheat pasta with lean turkey/chickpeas in marinara', meal_time: '20:30:00', date: todayStr, calories: 500, protein: '22g' }
        ]
      ];
    }

    const defaultDiets = dietOptions[0]; // day-of-week variation is already inside variables v

    let defaultExercises = [];
    if (this.userType === 'pregnant') {
      const pregnantOptions = [
        [
          { user_id: this.userId, exercise_name: 'Prenatal Pelvic Tilts', description: 'Gently eases back pain and strengthens core muscles.', duration: '10 mins', intensity: 'Low', calories: 40, video_url: 'https://www.youtube.com/results?search_query=prenatal+pelvic+tilts', exercise_time: '07:00:00', date: todayStr },
          { user_id: this.userId, exercise_name: 'Gentle Walk', description: `Refreshing prenatal walk in ${location}.`, duration: '20 mins', intensity: 'Low', calories: 80, video_url: 'https://www.youtube.com/results?search_query=walking+during+pregnancy', exercise_time: '17:30:00', date: todayStr },
          { user_id: this.userId, exercise_name: 'Side-Lying Leg Lifts', description: 'Improves circulation and strengthens lower body.', duration: '15 mins', intensity: 'Low', calories: 60, video_url: 'https://www.youtube.com/results?search_query=prenatal+leg+exercises', exercise_time: '10:00:00', date: todayStr }
        ],
        [
          { user_id: this.userId, exercise_name: 'Prenatal Neck & Shoulder Stretches', description: 'Relieves stress and tension in muscles.', duration: '10 mins', intensity: 'Low', calories: 30, video_url: 'https://www.youtube.com/results?search_query=prenatal+neck+stretch', exercise_time: '07:00:00', date: todayStr },
          { user_id: this.userId, exercise_name: 'Wall Squats with Ball', description: 'Strengthens legs safely support pelvic weight.', duration: '15 mins', intensity: 'Low', calories: 70, video_url: 'https://www.youtube.com/results?search_query=prenatal+wall+squats', exercise_time: '10:00:00', date: todayStr },
          { user_id: this.userId, exercise_name: 'Butterfly Stretch', description: 'Improves flexible groin and hip mobility.', duration: '12 mins', intensity: 'Low', calories: 35, video_url: 'https://www.youtube.com/results?search_query=prenatal+butterfly+stretch', exercise_time: '18:00:00', date: todayStr }
        ]
      ];
      defaultExercises = pregnantOptions[Math.floor(Math.random() * pregnantOptions.length)];
    } else if (this.userType === 'elder') {
      const elderOptions = [
        [
          { user_id: this.userId, exercise_name: 'Seated Arm Circles', description: 'Improves shoulder mobility and circulation.', duration: '5 mins', intensity: 'Low', calories: 20, video_url: 'https://www.youtube.com/results?search_query=seated+arm+circles+for+seniors', exercise_time: '08:00:00', date: todayStr },
          { user_id: this.userId, exercise_name: 'Chair Yoga Stretches', description: 'Gentle full-body stretching while seated.', duration: '15 mins', intensity: 'Low', calories: 50, video_url: 'https://www.youtube.com/results?search_query=chair+yoga+for+seniors', exercise_time: '11:00:00', date: todayStr },
          { user_id: this.userId, exercise_name: 'Wall Pushups', description: 'Builds light upper body strength safely.', duration: '10 mins', intensity: 'Low', calories: 40, video_url: 'https://www.youtube.com/results?search_query=wall+pushups+for+seniors', exercise_time: '16:00:00', date: todayStr }
        ],
        [
          { user_id: this.userId, exercise_name: 'Ankle Pumps', description: 'Seated mobility for circulation and lower leg fit.', duration: '10 mins', intensity: 'Low', calories: 25, video_url: 'https://www.youtube.com/results?search_query=ankle+pumps+for+elderly', exercise_time: '08:00:00', date: todayStr },
          { user_id: this.userId, exercise_name: 'Standing Side Bends (Hold Wall)', description: 'Stretching trunk safely with supporting weight.', duration: '10 mins', intensity: 'Low', calories: 35, video_url: 'https://www.youtube.com/results?search_query=standing+side+bends+seniors', exercise_time: '11:00:00', date: todayStr },
          { user_id: this.userId, exercise_name: 'Heel Raises with Support', description: 'Strengthens calves aids balance safely.', duration: '12 mins', intensity: 'Low', calories: 45, video_url: 'https://www.youtube.com/results?search_query=heel+raises+for+seniors', exercise_time: '15:30:00', date: todayStr }
        ]
      ];
      defaultExercises = elderOptions[Math.floor(Math.random() * elderOptions.length)];
    } else {
      const generalOptions = [
        [
          { user_id: this.userId, exercise_name: 'Brisk Walk', description: `Enjoy a refreshing walk in your local area in ${location}.`, duration: '30 mins', intensity: 'Moderate', calories: 150, video_url: 'https://www.youtube.com/results?search_query=brisk+walking+benefits', exercise_time: '07:00:00', date: todayStr },
          { user_id: this.userId, exercise_name: 'Jump Squats', description: 'High-intensity exercise to build power.', duration: '15 mins', intensity: 'High', calories: 120, video_url: 'https://www.youtube.com/results?search_query=jump+squats+tutorial', exercise_time: '11:00:00', date: todayStr },
          { user_id: this.userId, exercise_name: 'Full Body Stretching', description: 'Improves flexibility after a long day.', duration: '15 mins', intensity: 'Low', calories: 40, video_url: 'https://www.youtube.com/results?search_query=full+body+stretching+routine', exercise_time: '19:00:00', date: todayStr }
        ],
        [
          { user_id: this.userId, exercise_name: 'Slow Jogging', description: `Light morning cardio jog safely in ${location}.`, duration: '20 mins', intensity: 'Moderate', calories: 130, video_url: 'https://www.youtube.com/results?search_query=slow+jogging+benefits', exercise_time: '07:00:00', date: todayStr },
          { user_id: this.userId, exercise_name: 'Pushups / Kneeling Pushups', description: 'Builds primary upper strength effectively.', duration: '12 mins', intensity: 'Moderate', calories: 90, video_url: 'https://www.youtube.com/results?search_query=kneeling+pushups+form', exercise_time: '10:00:00', date: todayStr },
          { user_id: this.userId, exercise_name: 'Plank Hold', description: 'Core and posture support effectively.', duration: '5 mins', intensity: 'High', calories: 60, video_url: 'https://www.youtube.com/results?search_query=how+to+plank+form', exercise_time: '17:00:00', date: todayStr }
        ]
      ];
      defaultExercises = generalOptions[Math.floor(Math.random() * generalOptions.length)];
    }

    const exercisesWithMetadata = defaultExercises.map(e => ({ ...e, completed: false, createdAt: now }));

    // Clear existing plans for today (and items without a date) in fallback to prevent duplicates
    await Promise.all([
      this.db.collection('diets').deleteMany({ user_id: this.userId, $or: [{ date: todayStr }, { date: { $exists: false } }, { date: "" }, { date: null }] }),
      this.db.collection('exercises').deleteMany({ user_id: this.userId, $or: [{ date: todayStr }, { date: { $exists: false } }, { date: "" }, { date: null }] })
    ]);

    await Promise.all([
      this.db.collection('diets').insertMany(defaultDiets),
      this.db.collection('exercises').insertMany(exercisesWithMetadata)
    ]);
    
    logger.info('Generated regionally-aware fallback plan', { userId: this.userId, location });
  }
}

module.exports = HealthPlanGenerator;
