const express = require('express');
const asyncHandler = require('../middleware/asyncHandler');
const { addCaregiver, getCaregivers, respondInvitation, deleteCaregiver } = require('../controllers/caregiverController');

const router = express.Router();

router.post('/add', asyncHandler(addCaregiver));
router.get('/', asyncHandler(getCaregivers));
router.post('/respond', asyncHandler(respondInvitation));
router.post('/delete', asyncHandler(deleteCaregiver));

module.exports = router;
