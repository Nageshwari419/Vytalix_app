const express = require('express');
const asyncHandler = require('../middleware/asyncHandler');
const { addMedicine, getMedicines, updateMedicineStatus } = require('../controllers/medicineController');

const router = express.Router();

router.post('/add', asyncHandler(addMedicine));
router.get('/', asyncHandler(getMedicines));
router.post('/update-status', asyncHandler(updateMedicineStatus));

module.exports = router;
