const axios = require('axios');
const logger = require('./logger');
require('dotenv').config();

class AIService {
  constructor() {
    this.apiKey = process.env.GEMINI_API_KEY;
    this.apiUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';
  }

  /**
   * Generates a personalized health plan using Gemini AI
   * @param {Object} userProfile - Combined user and health profile data
   * @param {String} language - Preferred language (en/ta)
   * @returns {Object|null} - The generated plan or null on failure
   */
  async generateHealthPlan(userProfile, language = 'en') {
    if (!this.apiKey || this.apiKey === 'YOUR_API_KEY') {
      logger.warn('AIService: GEMINI_API_KEY is missing or invalid. AI generation skipped.');
      return null;
    }

    const profileSummary = this.constructProfileSummary(userProfile);
    logger.info('AIService: Generating plan for profile', { userId: userProfile._id || userProfile.userId, location: profileSummary.location });
    const prompt = this.constructPrompt(profileSummary, language);
    
    try {
      const response = await axios.post(`${this.apiUrl}?key=${this.apiKey}`, {
        contents: [{ parts: [{ text: prompt }] }],
        generationConfig: {
          temperature: 0.7,
          maxOutputTokens: 4096,
          responseMimeType: 'application/json'
        }
      }, {
        timeout: 45000 // 45s timeout
      });

      if (response.status === 200) {
        let text = response.data.candidates[0].content.parts[0].text;
        // Debug: save full AI response structure
        require('fs').writeFileSync('d:\\E\\MobileApplication\\Project\\backend-js\\raw_ai_response_full.json', JSON.stringify(response.data, null, 2));
        require('fs').writeFileSync('d:\\E\\MobileApplication\\Project\\backend-js\\raw_ai_response.txt', text);
        
        // Clean up markdown code blocks
        text = text.replace(/^```json\s*/i, '').replace(/```\s*$/, '');
        return JSON.parse(text.trim());
      }
    } catch (error) {
      logger.error('AI Service Error:', { 
        message: error.message, 
        response: error.response?.data 
      });
    }
    return null;
  }

  constructProfileSummary(userProfile) {
    return {
      userId: userProfile._id || userProfile.userId,
      userType: userProfile.userType || userProfile.user_type,
      age: userProfile.age,
      gender: userProfile.gender,
      bloodGroup: userProfile.bloodGroup,
      height_cm: userProfile.height_cm || userProfile.height || null,
      weight: userProfile.weight || null,
      weight_unit: userProfile.weight_unit || 'kg',
      bmi: userProfile.bmi || null,
      location: {
        country: userProfile.country || 'India',
        state: userProfile.state || '',
        district: userProfile.district || ''
      },
      conditions: userProfile.medicalConditions || userProfile.conditions || '',
      allergies: userProfile.allergies || '',
      medications: userProfile.currentMedications || userProfile.medications || '',
      pregnancy: (userProfile.userType === 'pregnant' || userProfile.user_type === 'pregnant') ? {
        trimester: userProfile.trimester,
        edd: userProfile.edd,
        isHighRisk: userProfile.isHighRiskPregnancy,
        riskFactors: userProfile.pregnancyRiskFactors,
        isFirstPregnancy: userProfile.isFirstPregnancy === true,
        hasThyroid: userProfile.hasThyroid === true,
        hasGestationalDiabetes: userProfile.hasGestationalDiabetes === true,
        hasHypertension: userProfile.hasHypertension === true
      } : null
    };
  }

  constructPrompt(profileSummary, language) {

    const langInstruction = (language === 'ta') 
      ? "Output ONLY in Tamil language." 
      : `Output in simple, encouraging English suitable for ${profileSummary.location.country}.`;

    const locationStr = `${profileSummary.location.state}, ${profileSummary.location.country}`;
    let conditionStr = profileSummary.conditions;
    if (profileSummary.pregnancy) {
      const p = profileSummary.pregnancy;
      if (p.hasThyroid) conditionStr += (conditionStr ? ', ' : '') + 'Thyroid';
      if (p.hasGestationalDiabetes) conditionStr += (conditionStr ? ', ' : '') + 'Gestational Diabetes';
      if (p.hasHypertension) conditionStr += (conditionStr ? ', ' : '') + 'Hypertension';
    }
    const timestamp = new Date().getTime();

    return `
      As a certified health assistant AI, generate a personalized 1-day health plan for this user profile:
      ${JSON.stringify(profileSummary)}
      
      SESSION SEED: ${timestamp} (Ensure this output is unique and different from previous suggestions).

      ${langInstruction}

      REQUIREMENTS:
      1. Diet: 4 meals (Breakfast, Lunch, Snacks, Supper(Dinner)). 
         - VARIETY: Be creative. Do NOT suggest the same dishes every time. Rotate between different regional specialties.
         - SPECIFIC DISHES: Use clear, specific food names (e.g., "Idli with Vegetable Sambar" instead of "Nutritious breakfast").
         - MULTIPLE ITEMS: For each meal type, provide 1-2 distinct food items to make the meal complete.
         - REGIONAL FOCUS (CRITICAL): The user is in ${locationStr}. You MUST prioritize diverse, strictly authentic traditional dishes from this EXACT State. Use local spices and staple items appropriate for that region (e.g., if South Indian: prioritze healthy Idlis, iron-rich chutneys, poriyal; if North Indian: prioritize rotis, light dal, parathas). Do not just state generic items.
         - REGIONAL TITLE: Provide a catchy regional title for each meal that reflects the local culture.
         - MEDICAL RULES: Ensure meals are strictly appropriate for these conditions: ${conditionStr}.
         - PREGNANCY: If pregnant, include specific nutrients for trimester ${profileSummary.pregnancy?.trimester}.
         ${profileSummary.userType === 'doctor' ? '- DOCTOR PROFILE: Prioritize "Healthy and Light" easily digestible meals (e.g., sprouts, salads, clear soups, light oats/idli or Ragi). Avoid heavy or oily foods.' : ''}
      2. Exercises: provide exactly 3-4 appropriate exercises. If in ${profileSummary.location.state}, suggest activities that can be done locally.
         - USER-TYPE SPECIFICITY: Exercises MUST be specifically tailored for a ${profileSummary.userType} user aged ${profileSummary.age}.
           - For Pregnant Users: Focus on prenatal yoga, pelvic floor exercises, and side-lying stretches.
           - For Elderly Users: Focus on joint mobility, seated stretches, and light balance exercises.
           - For Youngsters: Focus on stamina, strength, and active local sports or routines.
         - VARIETY: Provide a mix of stretching, cardio, and mobility.
         - Provide a real or highly relevant YouTube search link or specific video link for each exercise in the 'video_url' field.
         - Give a 1-sentence local context if possible.
       3. Medicines: YOU MUST create individual scheduled dosage checklist items for every medication listed in current medications: ${profileSummary.medications || 'None'}.
          - DOSAGE RULES: Provide clear doses (e.g., "1 Tablet", "10ml Syrup").
          - TIMING RULES: Must provide highly descriptive timings suitable for the profile stage (e.g. "Morning (Before Food)", "Night (After Food)", "Afternoon").
          - CHECKPOINT ITEMS: If no medications are listed, provide general daily health supplements appropriate for age (${profileSummary.age}) like Multivitamins or Calcium.
      4. Hospital Visits: 1 recommended follow-up or checkup.

      RETURN FORMAT:
      Output MUST be a valid JSON object with this exact structure:
      {
        "diet": [
          {"meal_type": "Breakfast", "plan_title": "Regional Title", "food_items": "Detailed specific food", "meal_time": "08:30:00", "calories": 350, "protein": "10g"},
          ...
        ],
        "exercises": [
          {"exercise_name": "Specific activity", "description": "Short description of the exercise and benefits", "duration": "20 mins", "intensity": "Low/Moderate/High", "calories": 50, "exercise_time": "07:00:00", "video_url": "https://www.youtube.com/results?search_query=brisk+walking+benefits"}
        ],
        "medicines": [
          {"medicine_name": "Medicine or Supplement", "dosage": "1 tablet", "reminder_time": "09:00:00"}
        ],
        "hospital_visits": [
          {"hospital_name": "Recommended Clinic", "visit_date": "YYYY-MM-DD", "visit_time": "10:00:00", "reason": "Monthly Checkup"}
        ]
      }
    `;
  }
}

module.exports = new AIService();
