const { body, validationResult } = require('express-validator');
const User = require('../models/User');
const Transaction = require('../models/Transaction');
const { logger } = require('../utils/logger');

class WalletController {
  // Validation rules
  static rechargeValidation = [
    body('method')
      .isIn(['orange_money', 'wave', 'card', 'bank'])
      .withMessage('Méthode de recharge invalide'),
    body('amount')
      .isFloat({ min: 1000, max: 1000000 })
      .withMessage('Montant invalide (1000 - 1,000,000 FCFA)'),
    body('phoneNumber')
      .optional()
      .matches(/^(\+221|221)?[76|77|78|33|70|76|77|78]\d{7}$/)
      .withMessage('Numéro de téléphone invalide'),
  ];

  static withdrawValidation = [
    body('amount')
      .isFloat({ min: 1000 })
      .withMessage('Montant minimum de retrait: 1000 FCFA'),
    body('agentCode')
      .isLength({ min: 6, max: 10 })
      .withMessage('Code agent invalide'),
  ];

  // Get wallet balance
  static async getBalance(req, res) {
    try {
      const user = await User.findById(req.user.id);

      res.json({
        success: true,
        data: {
          balance: user.balance,
          currency: 'FCFA',
          lastUpdated: user.updatedAt,
        },
      });
    } catch (error) {
      logger.error('Get balance error:', error);
      res.status(500).json({
        success: false,
        message: 'Erreur lors de la récupération du solde',
      });
    }
  }

  // Recharge wallet
  static async rechargeWallet(req, res) {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({
          success: false,
          message: 'Données de validation invalides',
          errors: errors.array(),
        });
      }

      const { method, amount, phoneNumber, cardNumber } = req.body;
      const userId = req.user.id;

      // Create recharge transaction
      const transaction = await Transaction.create({
        userId,
        type: 'recharge',
        amount,
        description: `Recharge via ${method.toUpperCase()}`,
        metadata: {
          method,
          phoneNumber,
          cardNumber,
          status: 'pending',
        },
      });

      // Simulate payment processing (in real implementation, integrate with payment gateways)
      try {
        // TODO: Integrate with actual payment gateways
        // For now, simulate successful payment
        await new Promise(resolve => setTimeout(resolve, 2000)); // Simulate processing time

        // Update transaction status
        await transaction.updateStatus('completed', {
          method,
          reference: `REF${Date.now()}`,
          processedAt: new Date(),
        });

        // Credit user balance
        const user = await User.findById(userId);
        await user.addToBalance(amount);

        logger.info(`Wallet recharged: ${userId} - ${amount} FCFA via ${method}`);

        res.json({
          success: true,
          message: 'Portefeuille rechargé avec succès',
          data: {
            transaction: transaction.toJSON(),
            newBalance: user.balance,
          },
        });
      } catch (paymentError) {
        // Payment failed
        await transaction.updateStatus('failed', {
          error: paymentError.message,
          method,
        });

        logger.error(`Recharge failed: ${userId} - ${paymentError.message}`);

        res.status(400).json({
          success: false,
          message: 'Échec de la recharge. Veuillez réessayer.',
        });
      }
    } catch (error) {
      logger.error('Recharge wallet error:', error);
      res.status(500).json({
        success: false,
        message: 'Erreur lors de la recharge du portefeuille',
      });
    }
  }

  // Withdraw money
  static async withdrawMoney(req, res) {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({
          success: false,
          message: 'Données de validation invalides',
          errors: errors.array(),
        });
      }

      const { amount, agentCode } = req.body;
      const userId = req.user.id;

      // Check user balance
      const user = await User.findById(userId);
      if (user.balance < amount) {
        return res.status(400).json({
          success: false,
          message: 'Solde insuffisant',
        });
      }

      // TODO: Validate agent code with agent database
      // For now, accept any 6-10 character code

      // Create withdrawal transaction
      const transaction = await Transaction.create({
        userId,
        type: 'withdrawal',
        amount,
        description: `Retrait via agent ${agentCode}`,
        metadata: {
          agentCode,
          status: 'pending',
        },
      });

      try {
        // TODO: Integrate with agent system
        // For now, simulate successful withdrawal
        await new Promise(resolve => setTimeout(resolve, 1500));

        // Debit user balance
        await user.subtractFromBalance(amount);

        // Update transaction status
        await transaction.updateStatus('completed', {
          agentCode,
          processedAt: new Date(),
          withdrawalReference: `WDR${Date.now()}`,
        });

        logger.info(`Money withdrawn: ${userId} - ${amount} FCFA via agent ${agentCode}`);

        res.json({
          success: true,
          message: 'Retrait effectué avec succès',
          data: {
            transaction: transaction.toJSON(),
            newBalance: user.balance,
            agentCode,
          },
        });
      } catch (withdrawalError) {
        await transaction.updateStatus('failed', {
          error: withdrawalError.message,
          agentCode,
        });

        logger.error(`Withdrawal failed: ${userId} - ${withdrawalError.message}`);

        res.status(400).json({
          success: false,
          message: 'Échec du retrait. Veuillez contacter l\'agent.',
        });
      }
    } catch (error) {
      logger.error('Withdraw money error:', error);
      res.status(500).json({
        success: false,
        message: 'Erreur lors du retrait',
      });
    }
  }

  // Transfer money
  static async transferMoney(req, res) {
    try {
      const { recipientPhone, amount, description } = req.body;
      const senderId = req.user.id;

      // Validate recipient phone
      if (!recipientPhone || !recipientPhone.match(/^(\+221|221)?[76|77|78|33|70|76|77|78]\d{7}$/)) {
        return res.status(400).json({
          success: false,
          message: 'Numéro de téléphone destinataire invalide',
        });
      }

      // Validate amount
      if (!amount || amount < 100 || amount > 500000) {
        return res.status(400).json({
          success: false,
          message: 'Montant invalide (100 - 500,000 FCFA)',
        });
      }

      // Check sender balance
      const sender = await User.findById(senderId);
      if (sender.balance < amount) {
        return res.status(400).json({
          success: false,
          message: 'Solde insuffisant',
        });
      }

      // Find recipient
      const recipient = await User.findByPhoneNumber(recipientPhone);
      if (!recipient) {
        return res.status(404).json({
          success: false,
          message: 'Destinataire non trouvé',
        });
      }

      // Prevent self-transfer
      if (sender.id === recipient.id) {
        return res.status(400).json({
          success: false,
          message: 'Vous ne pouvez pas vous transférer de l\'argent',
        });
      }

      // Create sender transaction
      const senderTransaction = await Transaction.create({
        userId: senderId,
        type: 'transfer',
        amount,
        description: description || `Transfert vers ${recipient.name}`,
        recipientPhone,
        recipientName: recipient.name,
      });

      // Create recipient transaction
      const recipientTransaction = await Transaction.create({
        userId: recipient.id,
        type: 'transfer',
        amount,
        description: `Reçu de ${sender.name}`,
        recipientPhone: sender.phoneNumber,
        recipientName: sender.name,
      });

      // Update balances
      await sender.subtractFromBalance(amount);
      await recipient.addToBalance(amount);

      // Update transaction statuses
      await senderTransaction.updateStatus('completed');
      await recipientTransaction.updateStatus('completed');

      logger.info(`Money transferred: ${senderId} -> ${recipient.id} - ${amount} FCFA`);

      res.json({
        success: true,
        message: 'Transfert effectué avec succès',
        data: {
          transaction: senderTransaction.toJSON(),
          recipient: {
            name: recipient.name,
            phoneNumber: recipient.phoneNumber,
          },
          newBalance: sender.balance,
        },
      });
    } catch (error) {
      logger.error('Transfer money error:', error);
      res.status(500).json({
        success: false,
        message: 'Erreur lors du transfert',
      });
    }
  }

  // Get wallet history
  static async getWalletHistory(req, res) {
    try {
      const userId = req.user.id;
      const page = parseInt(req.query.page) || 1;
      const limit = parseInt(req.query.limit) || 10;

      // Get transactions that affect wallet balance
      const filters = {
        type: ['transfer', 'payment', 'recharge', 'withdrawal'],
      };

      const result = await Transaction.findByUserId(userId, page, limit, filters);

      res.json({
        success: true,
        data: {
          transactions: result.transactions.map(t => t.toJSON()),
          pagination: result.pagination,
        },
      });
    } catch (error) {
      logger.error('Get wallet history error:', error);
      res.status(500).json({
        success: false,
        message: 'Erreur lors de la récupération de l\'historique',
      });
    }
  }

  // Get wallet statistics
  static async getWalletStats(req, res) {
    try {
      const userId = req.user.id;

      // Get transaction statistics for wallet operations
      const stats = await Transaction.getStats(userId, null);

      // Calculate additional wallet metrics
      const user = await User.findById(userId);

      res.json({
        success: true,
        data: {
          currentBalance: user.balance,
          totalTransactions: stats.total_transactions,
          totalVolume: stats.total_amount || 0,
          averageTransaction: stats.average_amount || 0,
          lastUpdated: user.updatedAt,
        },
      });
    } catch (error) {
      logger.error('Get wallet stats error:', error);
      res.status(500).json({
        success: false,
        message: 'Erreur lors de la récupération des statistiques',
      });
    }
  }
}

module.exports = WalletController;