s const jwt = require('jsonwebtoken');
const { body, validationResult } = require('express-validator');
const User = require('../models/User');
const { logger } = require('../utils/logger');
const { sendOTP, verifyOTP } = require('../services/otpService');

class AuthController {
  // Validation rules
  static registerValidation = [
    body('name')
      .trim()
      .isLength({ min: 2, max: 50 })
      .withMessage('Le nom doit contenir entre 2 et 50 caractères'),
    body('phoneNumber')
      .matches(/^[76337870]\d{7}$/)
      .withMessage('Numéro de téléphone invalide (9 chiffres commençant par 7, 6, 3, 0)'),
    body('email')
      .optional()
      .isEmail()
      .normalizeEmail()
      .withMessage('Adresse email invalide'),
    body('password')
      .isLength({ min: 8 })
      .matches(/^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)/)
      .withMessage('Le mot de passe doit contenir au moins 8 caractères avec majuscules, minuscules et chiffres'),
  ];

  static loginValidation = [
    body('phoneNumber')
      .matches(/^(\+221|221)?[76|77|78|33|70|76|77|78]\d{7}$/)
      .withMessage('Numéro de téléphone invalide'),
    body('password')
      .notEmpty()
      .withMessage('Mot de passe requis'),
  ];

  static otpValidation = [
    body('phoneNumber')
      .matches(/^(\+221|221)?[76|77|78|33|70|76|77|78]\d{7}$/)
      .withMessage('Numéro de téléphone invalide'),
    body('otp')
      .isLength({ min: 6, max: 6 })
      .isNumeric()
      .withMessage('Code OTP invalide (6 chiffres)'),
  ];

  // Register user
  static async register(req, res) {
    try {
      // Check validation errors
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({
          success: false,
          message: 'Données de validation invalides',
          errors: errors.array(),
        });
      }

      const { name, phoneNumber, email, password } = req.body;

      // Check if user already exists
      const existingUser = await User.findByPhoneNumber(phoneNumber);
      if (existingUser) {
        return res.status(409).json({
          success: false,
          message: 'Un utilisateur avec ce numéro existe déjà',
        });
      }

      // Create user
      const user = await User.create({
        name,
        phoneNumber,
        email,
        password,
      });

      // Send OTP for verification
      const otpSent = await sendOTP(phoneNumber);
      if (!otpSent) {
        logger.error(`Failed to send OTP to ${phoneNumber}`);
        // Don't fail registration, user can request OTP again
      }

      logger.info(`User registered: ${user.id} - ${phoneNumber}`);

      res.status(201).json({
        success: true,
        message: 'Utilisateur créé avec succès. Vérifiez votre téléphone pour le code OTP.',
        data: {
          userId: user.id,
          phoneNumber: user.phoneNumber,
          requiresVerification: true,
        },
      });
    } catch (error) {
      logger.error('Registration error:', error);
      res.status(500).json({
        success: false,
        message: 'Erreur lors de l\'inscription',
      });
    }
  }

  // Login user
  static async login(req, res) {
    try {
      // Check validation errors
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({
          success: false,
          message: 'Données de validation invalides',
          errors: errors.array(),
        });
      }

      const { phoneNumber, password } = req.body;

      // Find user
      const user = await User.findByPhoneNumber(phoneNumber);
      if (!user) {
        return res.status(401).json({
          success: false,
          message: 'Numéro de téléphone ou mot de passe incorrect',
        });
      }

      // Verify password
      const isValidPassword = await user.verifyPassword(password);
      if (!isValidPassword) {
        return res.status(401).json({
          success: false,
          message: 'Numéro de téléphone ou mot de passe incorrect',
        });
      }

      // Check if user is verified
      if (!user.isVerified) {
        return res.status(403).json({
          success: false,
          message: 'Compte non vérifié. Veuillez vérifier votre numéro de téléphone.',
          requiresVerification: true,
          phoneNumber: user.phoneNumber,
        });
      }

      // Update last login
      await user.updateLastLogin();

      // Generate tokens
      const accessToken = jwt.sign(
        {
          userId: user.id,
          phoneNumber: user.phoneNumber,
          role: user.role,
        },
        process.env.JWT_SECRET,
        { expiresIn: process.env.JWT_EXPIRES_IN }
      );

      const refreshToken = jwt.sign(
        { userId: user.id },
        process.env.JWT_REFRESH_SECRET,
        { expiresIn: process.env.JWT_REFRESH_EXPIRES_IN }
      );

      logger.info(`User logged in: ${user.id} - ${phoneNumber}`);

      res.json({
        success: true,
        message: 'Connexion réussie',
        data: {
          user: user.toJSON(),
          accessToken,
          refreshToken,
          expiresIn: process.env.JWT_EXPIRES_IN,
        },
      });
    } catch (error) {
      logger.error('Login error:', error);
      res.status(500).json({
        success: false,
        message: 'Erreur lors de la connexion',
      });
    }
  }

  // Send OTP
  static async sendOTP(req, res) {
    try {
      const { phoneNumber } = req.body;

      if (!phoneNumber || !phoneNumber.match(/^(\+221|221)?[76|77|78|33|70|76|77|78]\d{7}$/)) {
        return res.status(400).json({
          success: false,
          message: 'Numéro de téléphone invalide',
        });
      }

      // Check if user exists
      const user = await User.findByPhoneNumber(phoneNumber);
      if (!user) {
        return res.status(404).json({
          success: false,
          message: 'Utilisateur non trouvé',
        });
      }

      // Send OTP
      const otpSent = await sendOTP(phoneNumber);
      if (!otpSent) {
        return res.status(500).json({
          success: false,
          message: 'Erreur lors de l\'envoi du code OTP',
        });
      }

      logger.info(`OTP sent to: ${phoneNumber}`);

      res.json({
        success: true,
        message: 'Code OTP envoyé avec succès',
      });
    } catch (error) {
      logger.error('Send OTP error:', error);
      res.status(500).json({
        success: false,
        message: 'Erreur lors de l\'envoi du code OTP',
      });
    }
  }

  // Verify OTP
  static async verifyOTP(req, res) {
    try {
      // Check validation errors
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({
          success: false,
          message: 'Données de validation invalides',
          errors: errors.array(),
        });
      }

      const { phoneNumber, otp } = req.body;

      // Verify OTP
      const isValidOTP = await verifyOTP(phoneNumber, otp);
      if (!isValidOTP) {
        return res.status(400).json({
          success: false,
          message: 'Code OTP invalide ou expiré',
        });
      }

      // Find and update user
      const user = await User.findByPhoneNumber(phoneNumber);
      if (!user) {
        return res.status(404).json({
          success: false,
          message: 'Utilisateur non trouvé',
        });
      }

      await user.update({ isVerified: true });

      logger.info(`User verified: ${user.id} - ${phoneNumber}`);

      res.json({
        success: true,
        message: 'Numéro de téléphone vérifié avec succès',
        data: {
          userId: user.id,
          isVerified: true,
        },
      });
    } catch (error) {
      logger.error('Verify OTP error:', error);
      res.status(500).json({
        success: false,
        message: 'Erreur lors de la vérification du code OTP',
      });
    }
  }

  // Refresh token
  static async refreshToken(req, res) {
    try {
      const { refreshToken } = req.body;

      if (!refreshToken) {
        return res.status(400).json({
          success: false,
          message: 'Refresh token requis',
        });
      }

      // Verify refresh token
      const decoded = jwt.verify(refreshToken, process.env.JWT_REFRESH_SECRET);

      // Find user
      const user = await User.findById(decoded.userId);
      if (!user) {
        return res.status(404).json({
          success: false,
          message: 'Utilisateur non trouvé',
        });
      }

      // Generate new access token
      const accessToken = jwt.sign(
        {
          userId: user.id,
          phoneNumber: user.phoneNumber,
          role: user.role,
        },
        process.env.JWT_SECRET,
        { expiresIn: process.env.JWT_EXPIRES_IN }
      );

      res.json({
        success: true,
        data: {
          accessToken,
          expiresIn: process.env.JWT_EXPIRES_IN,
        },
      });
    } catch (error) {
      logger.error('Refresh token error:', error);
      res.status(401).json({
        success: false,
        message: 'Token de rafraîchissement invalide',
      });
    }
  }

  // Logout (client-side token removal is sufficient, but we can log it)
  static async logout(req, res) {
    try {
      // In a real implementation, you might want to blacklist the token
      // For now, just return success
      res.json({
        success: true,
        message: 'Déconnexion réussie',
      });
    } catch (error) {
      logger.error('Logout error:', error);
      res.status(500).json({
        success: false,
        message: 'Erreur lors de la déconnexion',
      });
    }
  }
}

module.exports = AuthController;