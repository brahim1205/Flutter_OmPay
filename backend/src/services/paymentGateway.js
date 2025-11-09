const axios = require('axios');
const crypto = require('crypto');
const { logger } = require('../utils/logger');

class PaymentGatewayService {
  // Orange Money API Integration
  static async processOrangeMoneyPayment(phoneNumber, amount, reference) {
    try {
      const config = {
        headers: {
          'Authorization': `Bearer ${process.env.ORANGE_MONEY_API_KEY}`,
          'Content-Type': 'application/json',
        },
      };

      const payload = {
        subscriberMsisdn: phoneNumber,
        amount: amount,
        currency: 'FCFA',
        externalId: reference,
        payeeNote: 'OMPay - Recharge portefeuille',
        payerMessage: 'Paiement OMPay',
      };

      const response = await axios.post(
        `${process.env.ORANGE_MONEY_BASE_URL}/payment`,
        payload,
        config
      );

      return {
        success: true,
        transactionId: response.data.transactionId,
        status: response.data.status,
        reference: reference,
      };
    } catch (error) {
      logger.error('Orange Money payment error:', error.response?.data || error.message);
      return {
        success: false,
        error: error.response?.data?.message || 'Erreur Orange Money',
      };
    }
  }

  // Wave API Integration
  static async processWavePayment(phoneNumber, amount, reference) {
    try {
      const timestamp = Date.now().toString();
      const payload = {
        amount: amount.toString(),
        currency: 'XOF',
        client_reference: reference,
        recipient: phoneNumber,
        sender: process.env.WAVE_SENDER_ID,
      };

      // Create signature for Wave API
      const signature = this.createWaveSignature(payload, timestamp);

      const config = {
        headers: {
          'Authorization': `Bearer ${process.env.WAVE_API_KEY}`,
          'X-Timestamp': timestamp,
          'X-Signature': signature,
          'Content-Type': 'application/json',
        },
      };

      const response = await axios.post(
        `${process.env.WAVE_BASE_URL}/transfers`,
        payload,
        config
      );

      return {
        success: true,
        transactionId: response.data.id,
        status: response.data.status,
        reference: reference,
      };
    } catch (error) {
      logger.error('Wave payment error:', error.response?.data || error.message);
      return {
        success: false,
        error: error.response?.data?.message || 'Erreur Wave',
      };
    }
  }

  // PayDunya API Integration
  static async processPayDunyaPayment(amount, customerInfo, reference) {
    try {
      const payload = {
        invoice: {
          items: [
            {
              name: 'Recharge OMPay',
              quantity: 1,
              unit_price: amount.toString(),
              total_price: amount.toString(),
            },
          ],
          total_amount: amount,
          description: 'Recharge portefeuille OMPay',
        },
        store: {
          name: 'OMPay',
          tagline: 'Paiements mobiles simplifiés',
          phone: process.env.PAYDUNYA_STORE_PHONE,
          postal_address: process.env.PAYDUNYA_STORE_ADDRESS,
        },
        custom_data: {
          reference: reference,
          customer_info: customerInfo,
        },
      };

      // Create signature for PayDunya
      const signature = this.createPayDunyaSignature(payload);

      const config = {
        headers: {
          'PAYDUNYA-MASTER-KEY': process.env.PAYDUNYA_MASTER_KEY,
          'PAYDUNYA-PRIVATE-KEY': process.env.PAYDUNYA_PRIVATE_KEY,
          'PAYDUNYA-TOKEN': process.env.PAYDUNYA_TOKEN,
          'Content-Type': 'application/json',
        },
      };

      const response = await axios.post(
        `${process.env.PAYDUNYA_BASE_URL}/api/v1/checkout-invoice/create`,
        payload,
        config
      );

      return {
        success: true,
        invoiceUrl: response.data.response_text,
        token: response.data.token,
        reference: reference,
      };
    } catch (error) {
      logger.error('PayDunya payment error:', error.response?.data || error.message);
      return {
        success: false,
        error: error.response?.data?.response_text || 'Erreur PayDunya',
      };
    }
  }

  // Utility methods for signatures
  static createWaveSignature(payload, timestamp) {
    const data = JSON.stringify(payload) + timestamp;
    return crypto
      .createHmac('sha256', process.env.WAVE_SECRET)
      .update(data)
      .digest('hex');
  }

  static createPayDunyaSignature(payload) {
    const data = JSON.stringify(payload);
    return crypto
      .createHmac('sha512', process.env.PAYDUNYA_PRIVATE_KEY)
      .update(data)
      .digest('hex');
  }

  // Generic payment processor
  static async processPayment(method, phoneNumber, amount, reference, customerInfo = {}) {
    switch (method.toLowerCase()) {
      case 'orange_money':
        return await this.processOrangeMoneyPayment(phoneNumber, amount, reference);

      case 'wave':
        return await this.processWavePayment(phoneNumber, amount, reference);

      case 'paydunya':
        return await this.processPayDunyaPayment(amount, customerInfo, reference);

      default:
        return {
          success: false,
          error: 'Méthode de paiement non supportée',
        };
    }
  }

  // Check payment status
  static async checkPaymentStatus(method, transactionId) {
    try {
      let endpoint, config;

      switch (method.toLowerCase()) {
        case 'orange_money':
          endpoint = `${process.env.ORANGE_MONEY_BASE_URL}/payment/${transactionId}`;
          config = {
            headers: {
              'Authorization': `Bearer ${process.env.ORANGE_MONEY_API_KEY}`,
            },
          };
          break;

        case 'wave':
          endpoint = `${process.env.WAVE_BASE_URL}/transfers/${transactionId}`;
          config = {
            headers: {
              'Authorization': `Bearer ${process.env.WAVE_API_KEY}`,
            },
          };
          break;

        default:
          return { success: false, error: 'Méthode non supportée' };
      }

      const response = await axios.get(endpoint, config);
      return {
        success: true,
        status: response.data.status,
        details: response.data,
      };
    } catch (error) {
      logger.error(`Payment status check error for ${method}:`, error.message);
      return {
        success: false,
        error: 'Erreur lors de la vérification du paiement',
      };
    }
  }

  // Refund payment
  static async refundPayment(method, transactionId, amount, reason = '') {
    try {
      let endpoint, payload, config;

      switch (method.toLowerCase()) {
        case 'orange_money':
          endpoint = `${process.env.ORANGE_MONEY_BASE_URL}/payment/${transactionId}/refund`;
          payload = { amount, reason };
          config = {
            headers: {
              'Authorization': `Bearer ${process.env.ORANGE_MONEY_API_KEY}`,
              'Content-Type': 'application/json',
            },
          };
          break;

        default:
          return { success: false, error: 'Méthode de remboursement non supportée' };
      }

      const response = await axios.post(endpoint, payload, config);
      return {
        success: true,
        refundId: response.data.refundId,
        status: response.data.status,
      };
    } catch (error) {
      logger.error(`Refund error for ${method}:`, error.message);
      return {
        success: false,
        error: 'Erreur lors du remboursement',
      };
    }
  }
}

module.exports = PaymentGatewayService;