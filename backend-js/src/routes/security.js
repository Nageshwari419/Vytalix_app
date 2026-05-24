const express = require('express');
const asyncHandler = require('../middleware/asyncHandler');
const { getSecurityEvents, getProtectionStatus, revokeEventStatus } = require('../controllers/securityController');

const router = express.Router();

router.get('/', asyncHandler(getProtectionStatus));
router.get('/events', asyncHandler(getSecurityEvents));

router.post('/events/:id/revoke', asyncHandler(revokeEventStatus));

module.exports = router;
