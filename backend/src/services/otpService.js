const twilio = require('twilio');
const crypto = require('crypto');
const { setCache, getCache, deleteCache } = require('../config/database');
const { logger } = require('../utils/logger');

// Twilio configuration (only initialize if credentials are provided and valid)
let twilioClient = null;
if (process.env.TWILIO_ACCOUNT_SID &&
    process.env.TWILIO_AUTH_TOKEN &&
    process.env.TWILIO_ACCOUNT_SID.startsWith('AC')) {
  twilioClient = twilio(
    process.env.TWILIO_ACCOUNT_SID,
    process.env.TWILIO_AUTH_TOKEN
  );
}

// OTP configuration
const OTP_LENGTH = 6;
const OTP_EXPIRY = 5 * 60; // 5 minutes in seconds

class OTPService {
  // Generate a random OTP
  static generateOTP() {
    return Math.floor(100000 + Math.random() * 900000).toString();
  }

  // Send OTP via SMS using Twilio
  static async sendOTP(phoneNumber) {
    try {
      // Ensure phone number has country code
      const formattedPhone = phoneNumber.startsWith('+')
        ? phoneNumber
        : `+221${phoneNumber.replace(/^221/, '')}`;

      const otp = this.generateOTP();

      // Store OTP in cache with expiry
      const cacheKey = `otp:${formattedPhone}`;
      await setCache(cacheKey, {
        otp: otp,
        attempts: 0,
        createdAt: Date.now(),
      }, OTP_EXPIRY);

      // Send SMS via Twilio
      if (process.env.NODE_ENV === 'production') {
        await twilioClient.messages.create({
          body: `Votre code de vérification OMPay est: ${otp}. Ce code expire dans 5 minutes.`,
          from: process.env.TWILIO_PHONE_NUMBER,
          to: formattedPhone,
        });
      } else {
        // In development, just log the OTP
        logger.info(`DEV MODE - OTP for ${formattedPhone}: ${otp}`);
      }

      logger.info(`OTP sent to ${formattedPhone}`);
      return true;
    } catch (error) {
      logger.error('Error sending OTP:', error);
      return false;
    }
  }

  // Verify OTP
  static async verifyOTP(phoneNumber, inputOTP) {
    try {
      // Ensure phone number has country code
      const formattedPhone = phoneNumber.startsWith('+')
        ? phoneNumber
        : `+221${phoneNumber.replace(/^221/, '')}`;

      const cacheKey = `otp:${formattedPhone}`;
      const otpData = await getCache(cacheKey);

      if (!otpData) {
        logger.warn(`OTP not found or expired for ${formattedPhone}`);
        return false;
      }

      // Check if OTP has expired
      const now = Date.now();
      const otpAge = (now - otpData.createdAt) / 1000; // in seconds

      if (otpAge > OTP_EXPIRY) {
        await deleteCache(cacheKey);
        logger.warn(`OTP expired for ${formattedPhone}`);
        return false;
      }

      // Check attempts (max 3 attempts)
      if (otpData.attempts >= 3) {
        await deleteCache(cacheKey);
        logger.warn(`Too many OTP attempts for ${formattedPhone}`);
        return false;
      }

      // Verify OTP
      if (otpData.otp === inputOTP) {
        // Success - delete OTP from cache
        await deleteCache(cacheKey);
        logger.info(`OTP verified successfully for ${formattedPhone}`);
        return true;
      } else {
        // Failed - increment attempts
        otpData.attempts += 1;
        await setCache(cacheKey, otpData, OTP_EXPIRY);
        logger.warn(`Invalid OTP attempt for ${formattedPhone} (${otpData.attempts}/3)`);
        return false;
      }
    } catch (error) {
      logger.error('Error verifying OTP:', error);
      return false;
    }
  }

  // Resend OTP (with rate limiting)
  static async resendOTP(phoneNumber) {
    try {
      // Ensure phone number has country code
      const formattedPhone = phoneNumber.startsWith('+')
        ? phoneNumber
        : `+221${phoneNumber.replace(/^221/, '')}`;

      const rateLimitKey = `otp_rate_limit:${formattedPhone}`;
      const rateLimitData = await getCache(rateLimitKey);

      if (rateLimitData) {
        // Rate limit: max 3 resends per hour
        if (rateLimitData.count >= 3) {
          const timeSinceFirstRequest = (Date.now() - rateLimitData.firstRequest) / 1000;
          if (timeSinceFirstRequest < 3600) { // 1 hour
            logger.warn(`Rate limit exceeded for OTP resend: ${formattedPhone}`);
            return { success: false, message: 'Trop de tentatives. Réessayez dans une heure.' };
          }
        }
      }

      // Send new OTP
      const otpSent = await this.sendOTP(formattedPhone);

      if (otpSent) {
        // Update rate limit
        const now = Date.now();
        const newRateLimitData = rateLimitData
          ? {
              count: rateLimitData.count + 1,
              firstRequest: rateLimitData.firstRequest,
            }
          : {
              count: 1,
              firstRequest: now,
            };

        await setCache(rateLimitKey, newRateLimitData, 3600); // 1 hour expiry

        return { success: true, message: 'Code OTP renvoyé avec succès' };
      } else {
        return { success: false, message: 'Erreur lors de l\'envoi du code OTP' };
      }
    } catch (error) {
      logger.error('Error resending OTP:', error);
      return { success: false, message: 'Erreur interne du serveur' };
    }
  }

  // Generate secure OTP for development/testing
  static generateSecureOTP() {
    return crypto.randomInt(100000, 999999).toString();
  }

  // Clean up expired OTPs (can be called by a cron job)
  static async cleanupExpiredOTPs() {
    try {
      // This would require Redis SCAN operation in production
      // For now, we'll rely on Redis TTL expiration
      logger.info('OTP cleanup completed (TTL-based)');
    } catch (error) {
      logger.error('Error during OTP cleanup:', error);
    }
  }
}

module.exports = {
  sendOTP: OTPService.sendOTP.bind(OTPService),
  verifyOTP: OTPService.verifyOTP.bind(OTPService),
  resendOTP: OTPService.resendOTP.bind(OTPService),
  generateSecureOTP: OTPService.generateSecureOTP.bind(OTPService),
  cleanupExpiredOTPs: OTPService.cleanupExpiredOTPs.bind(OTPService),
};