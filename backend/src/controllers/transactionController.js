const { body, validationResult } = require('express-validator');
const Transaction = require('../models/Transaction');
const User = require('../models/User');
const { logger } = require('../utils/logger');

class TransactionController {
  // Validation rules
  static createTransactionValidation = [
    body('type')
      .isIn(['transfer', 'payment', 'recharge', 'withdrawal'])
      .withMessage('Type de transaction invalide'),
    body('amount')
      .isFloat({ min: 100 })
      .withMessage('Le montant doit être d\'au moins 100 FCFA'),
    body('description')
      .trim()
      .isLength({ min: 3, max: 255 })
      .withMessage('Description invalide (3-255 caractères)'),
    body('recipientPhone')
      .optional()
      .matches(/^(\+221|221)?[76|77|78|33|70|76|77|78]\d{7}$/)
      .withMessage('Numéro de téléphone destinataire invalide'),
  ];

  // Create transaction
  static async createTransaction(req, res) {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({
          success: false,
          message: 'Données de validation invalides',
          errors: errors.array(),
        });
      }

      const { type, amount, description, recipientPhone, recipientName } = req.body;
      const userId = req.user.id;

      // Check user balance for transfers and payments
      if (type === 'transfer' || type === 'payment') {
        const user = await User.findById(userId);
        if (user.balance < amount) {
          return res.status(400).json({
            success: false,
            message: 'Solde insuffisant',
          });
        }
      }

      // Create transaction
      const transaction = await Transaction.create({
        userId,
        type,
        amount,
        description,
        recipientPhone,
        recipientName,
      });

      // Update user balance for immediate transactions
      if (type === 'transfer' || type === 'payment') {
        const user = await User.findById(userId);
        await user.subtractFromBalance(amount);
      } else if (type === 'recharge') {
        const user = await User.findById(userId);
        await user.addToBalance(amount);
      }

      // For transfers, create corresponding transaction for recipient
      if (type === 'transfer' && recipientPhone) {
        try {
          const recipient = await User.findByPhoneNumber(recipientPhone);
          if (recipient) {
            await Transaction.create({
              userId: recipient.id,
              type: 'transfer',
              amount,
              description: `Reçu de ${req.user.name}`,
              recipientPhone: req.user.phoneNumber,
              recipientName: req.user.name,
            });

            // Credit recipient's balance
            await recipient.addToBalance(amount);
          }
        } catch (recipientError) {
          logger.error('Error creating recipient transaction:', recipientError);
          // Continue with main transaction even if recipient transaction fails
        }
      }

      logger.info(`Transaction created: ${transaction.id} - ${type} - ${amount} FCFA`);

      res.status(201).json({
        success: true,
        message: 'Transaction créée avec succès',
        data: transaction.toJSON(),
      });
    } catch (error) {
      logger.error('Create transaction error:', error);
      res.status(500).json({
        success: false,
        message: 'Erreur lors de la création de la transaction',
      });
    }
  }

  // Get user transactions
  static async getUserTransactions(req, res) {
    try {
      const userId = req.user.id;
      const page = parseInt(req.query.page) || 1;
      const limit = parseInt(req.query.limit) || 20;
      const filters = {};

      if (req.query.type) filters.type = req.query.type;
      if (req.query.status) filters.status = req.query.status;
      if (req.query.dateFrom) filters.dateFrom = new Date(req.query.dateFrom);
      if (req.query.dateTo) filters.dateTo = new Date(req.query.dateTo);

      const result = await Transaction.findByUserId(userId, page, limit, filters);

      res.json({
        success: true,
        data: {
          transactions: result.transactions.map(t => t.toJSON()),
          pagination: result.pagination,
        },
      });
    } catch (error) {
      logger.error('Get user transactions error:', error);
      res.status(500).json({
        success: false,
        message: 'Erreur lors de la récupération des transactions',
      });
    }
  }

  // Get transaction by ID
  static async getTransactionById(req, res) {
    try {
      const { id } = req.params;
      const userId = req.user.id;

      const transaction = await Transaction.findById(id);
      if (!transaction) {
        return res.status(404).json({
          success: false,
          message: 'Transaction non trouvée',
        });
      }

      // Check if user owns this transaction or is admin
      if (transaction.userId !== userId && req.user.role !== 'admin') {
        return res.status(403).json({
          success: false,
          message: 'Accès non autorisé',
        });
      }

      res.json({
        success: true,
        data: transaction.toJSON(),
      });
    } catch (error) {
      logger.error('Get transaction by ID error:', error);
      res.status(500).json({
        success: false,
        message: 'Erreur lors de la récupération de la transaction',
      });
    }
  }

  // Get transaction statistics
  static async getTransactionStats(req, res) {
    try {
      const userId = req.user.role === 'admin' ? null : req.user.id;
      const dateRange = req.query.dateRange ? JSON.parse(req.query.dateRange) : null;

      const stats = await Transaction.getStats(userId, dateRange);

      res.json({
        success: true,
        data: stats,
      });
    } catch (error) {
      logger.error('Get transaction stats error:', error);
      res.status(500).json({
        success: false,
        message: 'Erreur lors de la récupération des statistiques',
      });
    }
  }

  // Cancel transaction (if pending)
  static async cancelTransaction(req, res) {
    try {
      const { id } = req.params;
      const userId = req.user.id;

      const transaction = await Transaction.findById(id);
      if (!transaction) {
        return res.status(404).json({
          success: false,
          message: 'Transaction non trouvée',
        });
      }

      // Check if user owns this transaction
      if (transaction.userId !== userId) {
        return res.status(403).json({
          success: false,
          message: 'Accès non autorisé',
        });
      }

      // Check if transaction can be cancelled
      if (transaction.status !== 'pending') {
        return res.status(400).json({
          success: false,
          message: 'Cette transaction ne peut pas être annulée',
        });
      }

      // Refund amount if it was debited
      if (transaction.type === 'transfer' || transaction.type === 'payment') {
        const user = await User.findById(userId);
        await user.addToBalance(transaction.amount);
      }

      await transaction.updateStatus('cancelled');

      logger.info(`Transaction cancelled: ${transaction.id}`);

      res.json({
        success: true,
        message: 'Transaction annulée avec succès',
        data: transaction.toJSON(),
      });
    } catch (error) {
      logger.error('Cancel transaction error:', error);
      res.status(500).json({
        success: false,
        message: 'Erreur lors de l\'annulation de la transaction',
      });
    }
  }

  // Get global statistics (admin only)
  static async getGlobalStats(req, res) {
    try {
      const dateRange = req.query.dateRange ? JSON.parse(req.query.dateRange) : null;
      const stats = await Transaction.getGlobalStats(dateRange);

      res.json({
        success: true,
        data: stats,
      });
    } catch (error) {
      logger.error('Get global stats error:', error);
      res.status(500).json({
        success: false,
        message: 'Erreur lors de la récupération des statistiques globales',
      });
    }
  }

  // Get all transactions (admin only)
  static async getAllTransactions(req, res) {
    try {
      const page = parseInt(req.query.page) || 1;
      const limit = parseInt(req.query.limit) || 20;
      const filters = {};

      if (req.query.userId) filters.userId = req.query.userId;
      if (req.query.type) filters.type = req.query.type;
      if (req.query.status) filters.status = req.query.status;
      if (req.query.dateFrom) filters.dateFrom = new Date(req.query.dateFrom);
      if (req.query.dateTo) filters.dateTo = new Date(req.query.dateTo);

      const result = await Transaction.getTransactionsForAdmin(page, limit, filters);

      res.json({
        success: true,
        data: {
          transactions: result.transactions,
          pagination: result.pagination,
        },
      });
    } catch (error) {
      logger.error('Get all transactions error:', error);
      res.status(500).json({
        success: false,
        message: 'Erreur lors de la récupération des transactions',
      });
    }
  }
}

module.exports = TransactionController;