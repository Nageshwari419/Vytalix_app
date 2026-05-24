const express = require('express');
const asyncHandler = require('../middleware/asyncHandler');
const { addExercise, getExercises, updateExerciseStatus } = require('../controllers/exerciseController');

const router = express.Router();

router.post('/add', asyncHandler(addExercise));
router.get('/', asyncHandler(getExercises));
router.post('/update-status', asyncHandler(updateExerciseStatus));

module.exports = router;
