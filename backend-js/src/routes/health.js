const express = require('express');
const asyncHandler = require('../middleware/asyncHandler');
const { addReading, getReadings, addSymptom, getTodaySchedule } = require('../controllers/healthController');
const { getDiets, updateDietStatus, deleteDiet } = require('../controllers/dietController');
const { getExercises, updateExerciseStatus, deleteExercise, updateExerciseTime } = require('../controllers/exerciseController');
const { getMedicines, updateMedicineStatus, addMedicine, deleteMedicine } = require('../controllers/medicineController');
const { generatePlan } = require('../controllers/healthPlanController');

const router = express.Router();

router.post('/add-reading', asyncHandler(addReading));
router.get('/readings', asyncHandler(getReadings));
router.post('/add-symptom', asyncHandler(addSymptom));
router.get('/today-schedule', asyncHandler(getTodaySchedule));

// Grouped routes for Flutter compatibility
router.get('/diets', asyncHandler(getDiets));
router.post('/diets/update-status', asyncHandler(updateDietStatus));
router.post('/diets/delete', asyncHandler(deleteDiet));

router.get('/exercises', asyncHandler(getExercises));
router.post('/exercises/update-status', asyncHandler(updateExerciseStatus));
router.post('/exercises/update-time', asyncHandler(updateExerciseTime));
router.post('/exercises/delete', asyncHandler(deleteExercise));

router.get('/medicines', asyncHandler(getMedicines));
router.post('/medicines/add', asyncHandler(addMedicine));
router.post('/medicines/update-status', asyncHandler(updateMedicineStatus));
router.post('/medicines/delete', asyncHandler(deleteMedicine));

const localHealthPredictor = require('../services/LocalHealthPredictor');

router.post('/ai-diet', asyncHandler(async (req, res) => {
    const result = await localHealthPredictor.predict(req.body);
    res.json(result);
}));

router.post('/generate-all', asyncHandler(generatePlan));

module.exports = router;
