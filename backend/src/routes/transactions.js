const express = require('express');
const TransactionController = require('../controllers/transactionController');
const { authenticateToken, requireUserOrAbove } = require('../middleware/auth');

const router = express.Router();

// All transaction routes require authentication
router.use(authenticateToken);

// POST /api/transactions - Create transaction
router.post(
  '/',
  requireUserOrAbove,
  TransactionController.createTransactionValidation,
  TransactionController.createTransaction
);

// GET /api/transactions - Get user transactions
router.get(
  '/',
  requireUserOrAbove,
  TransactionController.getUserTransactions
);

// GET /api/transactions/stats - Get transaction statistics
router.get(
  '/stats',
  requireUserOrAbove,
  TransactionController.getTransactionStats
);

// GET /api/transactions/:id - Get transaction by ID
router.get(
  '/:id',
  requireUserOrAbove,
  TransactionController.getTransactionById
);

// PUT /api/transactions/:id/cancel - Cancel transaction
router.put(
  '/:id/cancel',
  requireUserOrAbove,
  TransactionController.cancelTransaction
);

module.exports = router;