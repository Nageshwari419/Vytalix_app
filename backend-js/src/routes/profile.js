const express = require('express');
const asyncHandler = require('../middleware/asyncHandler');
const { getProfile, updateProfile } = require('../controllers/profileController');

const router = express.Router();

router.get('/', asyncHandler(getProfile));
router.post('/update', asyncHandler(updateProfile));

module.exports = router;
