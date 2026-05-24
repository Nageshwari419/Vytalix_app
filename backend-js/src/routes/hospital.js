const express = require('express');
const asyncHandler = require('../middleware/asyncHandler');
const { addVisit, getVisits, deleteVisit } = require('../controllers/hospitalController');

const router = express.Router();

router.post('/add', asyncHandler(addVisit));
router.get('/', asyncHandler(getVisits));
router.post('/delete', asyncHandler(deleteVisit));

module.exports = router;
