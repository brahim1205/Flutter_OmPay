const express = require('express');
const WalletController = require('../controllers/walletController');
const { authenticateToken, requireUserOrAbove } = require('../middleware/auth');

const router = express.Router();

// All wallet routes require authentication
router.use(authenticateToken);

// GET /api/wallet/balance - Get wallet balance
router.get(
  '/balance',
  requireUserOrAbove,
  WalletController.getBalance
);

// POST /api/wallet/recharge - Recharge wallet
router.post(
  '/recharge',
  requireUserOrAbove,
  WalletController.rechargeValidation,
  WalletController.rechargeWallet
);

// POST /api/wallet/withdraw - Withdraw money
router.post(
  '/withdraw',
  requireUserOrAbove,
  WalletController.withdrawValidation,
  WalletController.withdrawMoney
);

// POST /api/wallet/transfer - Transfer money
router.post(
  '/transfer',
  requireUserOrAbove,
  WalletController.transferMoney
);

// GET /api/wallet/history - Get wallet transaction history
router.get(
  '/history',
  requireUserOrAbove,
  WalletController.getWalletHistory
);

// GET /api/wallet/stats - Get wallet statistics
router.get(
  '/stats',
  requireUserOrAbove,
  WalletController.getWalletStats
);

module.exports = router;