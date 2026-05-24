const express = require('express');
const asyncHandler = require('../middleware/asyncHandler');
const { login, verifyLogin, register, forgotPassword, resetPassword } = require('../controllers/authController');
const { sendOTP, verifyOTP, sendPhoneOTP, verifyPhoneOTP } = require('../controllers/otpController');

const router = express.Router();

router.post('/login', asyncHandler(login));
router.post('/verify-login', asyncHandler(verifyLogin));
router.post('/register', asyncHandler(register));
router.post('/forgot-password', asyncHandler(forgotPassword));
router.post('/reset-password', asyncHandler(resetPassword));
router.post('/send-otp', asyncHandler(sendOTP));
router.post('/verify-otp', asyncHandler(verifyOTP));
router.post('/send-phone-otp', asyncHandler(sendPhoneOTP));
router.post('/verify-phone-otp', asyncHandler(verifyPhoneOTP));

module.exports = router;
