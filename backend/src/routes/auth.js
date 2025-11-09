const express = require('express');
const AuthController = require('../controllers/authController');

const router = express.Router();

// POST /api/auth/register
router.post(
  '/register',
  AuthController.registerValidation,
  AuthController.register
);

// POST /api/auth/login
router.post(
  '/login',
  AuthController.loginValidation,
  AuthController.login
);

// POST /api/auth/send-otp
router.post('/send-otp', AuthController.sendOTP);

// POST /api/auth/verify-otp
router.post(
  '/verify-otp',
  AuthController.otpValidation,
  AuthController.verifyOTP
);

// POST /api/auth/refresh
router.post('/refresh', AuthController.refreshToken);

// POST /api/auth/logout
router.post('/logout', AuthController.logout);

module.exports = router;