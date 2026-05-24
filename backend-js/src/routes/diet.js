const express = require('express');
const asyncHandler = require('../middleware/asyncHandler');
const { addDiet, getDiets, updateDietStatus } = require('../controllers/dietController');

const router = express.Router();

router.post('/add', asyncHandler(addDiet));
router.get('/', asyncHandler(getDiets));
router.post('/update-status', asyncHandler(updateDietStatus));

module.exports = router;
