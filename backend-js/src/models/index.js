const userModel = require('./userModel');
const healthProfileModel = require('./healthProfileModel');
const securityEventModel = require('./securityEventModel');
const healthPlanModel = require('./healthPlanModel');
const caregiverModel = require('./caregiverModel');
const dietModel = require('./dietModel');
const exerciseModel = require('./exerciseModel');
const medicineModel = require('./medicineModel');
const healthReadingModel = require('./healthReadingModel');
const symptomModel = require('./symptomModel');
const hospitalModel = require('./hospitalModel');

const caregiverActivityModel = require('./caregiverActivityModel');

module.exports = {
  user: userModel,
  healthProfile: healthProfileModel,
  securityEvent: securityEventModel,
  healthPlan: healthPlanModel,
  caregiver: caregiverModel,
  diet: dietModel,
  exercise: exerciseModel,
  medicine: medicineModel,
  healthReading: healthReadingModel,
  symptom: symptomModel,
  hospital: hospitalModel,
  caregiverActivity: caregiverActivityModel
};
