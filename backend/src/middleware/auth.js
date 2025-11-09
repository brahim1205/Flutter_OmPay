const jwt = require('jsonwebtoken');
const User = require('../models/User');
const { logger } = require('../utils/logger');

// Middleware to verify JWT token
const authenticateToken = async (req, res, next) => {
  try {
    const authHeader = req.headers['authorization'];
    const token = authHeader && authHeader.split(' ')[1]; // Bearer TOKEN

    if (!token) {
      return res.status(401).json({
        success: false,
        message: 'Token d\'accès requis',
      });
    }

    // Verify token
    const decoded = jwt.verify(token, process.env.JWT_SECRET);

    // Get user from database
    const user = await User.findById(decoded.userId);
    if (!user) {
      return res.status(401).json({
        success: false,
        message: 'Utilisateur non trouvé',
      });
    }

    // Check if user is active
    if (!user.isActive) {
      return res.status(401).json({
        success: false,
        message: 'Compte désactivé',
      });
    }

    // Attach user to request
    req.user = user;
    next();
  } catch (error) {
    if (error.name === 'TokenExpiredError') {
      return res.status(401).json({
        success: false,
        message: 'Token expiré',
        code: 'TOKEN_EXPIRED',
      });
    } else if (error.name === 'JsonWebTokenError') {
      return res.status(401).json({
        success: false,
        message: 'Token invalide',
      });
    } else {
      logger.error('Auth middleware error:', error);
      return res.status(500).json({
        success: false,
        message: 'Erreur d\'authentification',
      });
    }
  }
};

// Middleware to check if user has required role
const requireRole = (...roles) => {
  return (req, res, next) => {
    if (!req.user) {
      return res.status(401).json({
        success: false,
        message: 'Authentification requise',
      });
    }

    if (!roles.includes(req.user.role)) {
      return res.status(403).json({
        success: false,
        message: 'Permissions insuffisantes',
      });
    }

    next();
  };
};

// Middleware for admin only
const requireAdmin = requireRole('admin');

// Middleware for agent or admin
const requireAgentOrAdmin = requireRole('agent', 'admin');

// Middleware for user, agent, or admin
const requireUserOrAbove = requireRole('user', 'agent', 'admin');

// Optional authentication (doesn't fail if no token)
const optionalAuth = async (req, res, next) => {
  try {
    const authHeader = req.headers['authorization'];
    const token = authHeader && authHeader.split(' ')[1];

    if (token) {
      const decoded = jwt.verify(token, process.env.JWT_SECRET);
      const user = await User.findById(decoded.userId);

      if (user && user.isActive) {
        req.user = user;
      }
    }

    next();
  } catch (error) {
    // Ignore auth errors for optional auth
    next();
  }
};

// Middleware to refresh token if close to expiry
const refreshTokenIfNeeded = async (req, res, next) => {
  try {
    if (req.user) {
      const token = req.headers['authorization']?.split(' ')[1];
      if (token) {
        const decoded = jwt.decode(token);
        const now = Math.floor(Date.now() / 1000);
        const timeToExpiry = decoded.exp - now;

        // If token expires in less than 5 minutes, add refresh token to response
        if (timeToExpiry < 300) {
          const refreshToken = jwt.sign(
            { userId: req.user.id },
            process.env.JWT_REFRESH_SECRET,
            { expiresIn: process.env.JWT_REFRESH_EXPIRES_IN }
          );

          // Add refresh token to response headers
          res.set('X-Refresh-Token', refreshToken);
        }
      }
    }

    next();
  } catch (error) {
    // Ignore errors and continue
    next();
  }
};

module.exports = {
  authenticateToken,
  requireRole,
  requireAdmin,
  requireAgentOrAdmin,
  requireUserOrAbove,
  optionalAuth,
  refreshTokenIfNeeded,
};