const { query } = require('../config/database');
const { v4: uuidv4 } = require('uuid');

class Transaction {
  constructor(data) {
    this.id = data.id;
    this.userId = data.user_id;
    this.type = data.type; // 'transfer', 'payment', 'recharge', 'withdrawal'
    this.amount = parseFloat(data.amount);
    this.description = data.description;
    this.recipientPhone = data.recipient_phone;
    this.recipientName = data.recipient_name;
    this.status = data.status; // 'pending', 'completed', 'failed', 'cancelled'
    this.reference = data.reference;
    this.metadata = data.metadata || {};
    this.createdAt = data.created_at;
    this.updatedAt = data.updated_at;
    this.completedAt = data.completed_at;
  }

  // Create a new transaction
  static async create(transactionData) {
    const {
      userId,
      type,
      amount,
      description,
      recipientPhone,
      recipientName,
      reference,
      metadata = {},
    } = transactionData;

    const id = uuidv4();
    const now = new Date();

    const queryText = `
      INSERT INTO transactions (
        id, user_id, type, amount, description, recipient_phone,
        recipient_name, status, reference, metadata, created_at, updated_at
      )
      VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12)
      RETURNING *
    `;

    const values = [
      id,
      userId,
      type,
      amount,
      description,
      recipientPhone || null,
      recipientName || null,
      'pending', // initial status
      reference || null,
      JSON.stringify(metadata),
      now,
      now,
    ];

    const result = await query(queryText, values);
    return new Transaction(result.rows[0]);
  }

  // Find transaction by ID
  static async findById(id) {
    const queryText = 'SELECT * FROM transactions WHERE id = $1';
    const result = await query(queryText, [id]);

    if (result.rows.length === 0) {
      return null;
    }

    return new Transaction(result.rows[0]);
  }

  // Find transactions by user ID with pagination
  static async findByUserId(userId, page = 1, limit = 20, filters = {}) {
    const offset = (page - 1) * limit;
    let whereClause = 'WHERE user_id = $1';
    const values = [userId];
    let paramCount = 2;

    if (filters.type) {
      whereClause += ` AND type = $${paramCount}`;
      values.push(filters.type);
      paramCount++;
    }

    if (filters.status) {
      whereClause += ` AND status = $${paramCount}`;
      values.push(filters.status);
      paramCount++;
    }

    if (filters.dateFrom) {
      whereClause += ` AND created_at >= $${paramCount}`;
      values.push(filters.dateFrom);
      paramCount++;
    }

    if (filters.dateTo) {
      whereClause += ` AND created_at <= $${paramCount}`;
      values.push(filters.dateTo);
      paramCount++;
    }

    const queryText = `
      SELECT *, COUNT(*) OVER() as total_count
      FROM transactions
      ${whereClause}
      ORDER BY created_at DESC
      LIMIT $${paramCount} OFFSET $${paramCount + 1}
    `;

    values.push(limit, offset);

    const result = await query(queryText, values);

    const totalCount = result.rows.length > 0 ? parseInt(result.rows[0].total_count) : 0;

    return {
      transactions: result.rows.map(row => new Transaction(row)),
      pagination: {
        page,
        limit,
        total: totalCount,
        pages: Math.ceil(totalCount / limit),
      },
    };
  }

  // Update transaction status
  async updateStatus(status, metadata = {}) {
    const now = new Date();
    const updateData = {
      status,
      updated_at: now,
    };

    if (status === 'completed') {
      updateData.completed_at = now;
    }

    // Merge metadata
    const currentMetadata = { ...this.metadata, ...metadata };
    updateData.metadata = JSON.stringify(currentMetadata);

    const queryText = `
      UPDATE transactions
      SET status = $1, updated_at = $2, completed_at = $3, metadata = $4
      WHERE id = $5
      RETURNING *
    `;

    const values = [
      status,
      updateData.updated_at,
      updateData.completed_at || null,
      updateData.metadata,
      this.id,
    ];

    const result = await query(queryText, values);
    Object.assign(this, result.rows[0]);
    return this;
  }

  // Get transaction statistics
  static async getStats(userId = null, dateRange = null) {
    let whereClause = '';
    const values = [];
    let paramCount = 1;

    if (userId) {
      whereClause += ` WHERE user_id = $${paramCount}`;
      values.push(userId);
      paramCount++;
    }

    if (dateRange) {
      const dateFilter = userId ? ' AND' : ' WHERE';
      whereClause += `${dateFilter} created_at >= $${paramCount} AND created_at <= $${paramCount + 1}`;
      values.push(dateRange.start, dateRange.end);
    }

    const queryText = `
      SELECT
        COUNT(*) as total_transactions,
        COUNT(CASE WHEN status = 'completed' THEN 1 END) as completed_transactions,
        COUNT(CASE WHEN status = 'pending' THEN 1 END) as pending_transactions,
        COUNT(CASE WHEN status = 'failed' THEN 1 END) as failed_transactions,
        SUM(CASE WHEN status = 'completed' THEN amount ELSE 0 END) as total_amount,
        AVG(CASE WHEN status = 'completed' THEN amount ELSE NULL END) as average_amount,
        COUNT(CASE WHEN type = 'transfer' AND status = 'completed' THEN 1 END) as transfer_count,
        COUNT(CASE WHEN type = 'payment' AND status = 'completed' THEN 1 END) as payment_count,
        COUNT(CASE WHEN type = 'recharge' AND status = 'completed' THEN 1 END) as recharge_count,
        COUNT(CASE WHEN type = 'withdrawal' AND status = 'completed' THEN 1 END) as withdrawal_count
      FROM transactions
      ${whereClause}
    `;

    const result = await query(queryText, values);
    return result.rows[0];
  }

  // Get global transaction statistics for admin
  static async getGlobalStats(dateRange = null) {
    let whereClause = '';
    const values = [];
    let paramCount = 1;

    if (dateRange) {
      whereClause = ' WHERE created_at >= $1 AND created_at <= $2';
      values.push(dateRange.start, dateRange.end);
    }

    const queryText = `
      SELECT
        COUNT(*) as total_transactions,
        COUNT(CASE WHEN status = 'completed' THEN 1 END) as completed_transactions,
        SUM(CASE WHEN status = 'completed' THEN amount ELSE 0 END) as total_volume,
        COUNT(DISTINCT user_id) as active_users,
        AVG(CASE WHEN status = 'completed' THEN amount ELSE NULL END) as average_transaction,
        COUNT(CASE WHEN type = 'transfer' THEN 1 END) as transfers,
        COUNT(CASE WHEN type = 'payment' THEN 1 END) as payments,
        COUNT(CASE WHEN type = 'recharge' THEN 1 END) as recharges,
        COUNT(CASE WHEN type = 'withdrawal' THEN 1 END) as withdrawals
      FROM transactions
      ${whereClause}
    `;

    const result = await query(queryText, values);
    return result.rows[0];
  }

  // Get transactions with filters for admin
  static async getTransactionsForAdmin(page = 1, limit = 20, filters = {}) {
    const offset = (page - 1) * limit;
    let whereClause = '';
    const values = [];
    let paramCount = 1;

    const filterConditions = [];

    if (filters.userId) {
      filterConditions.push(`user_id = $${paramCount}`);
      values.push(filters.userId);
      paramCount++;
    }

    if (filters.type) {
      filterConditions.push(`type = $${paramCount}`);
      values.push(filters.type);
      paramCount++;
    }

    if (filters.status) {
      filterConditions.push(`status = $${paramCount}`);
      values.push(filters.status);
      paramCount++;
    }

    if (filters.dateFrom) {
      filterConditions.push(`created_at >= $${paramCount}`);
      values.push(filters.dateFrom);
      paramCount++;
    }

    if (filters.dateTo) {
      filterConditions.push(`created_at <= $${paramCount}`);
      values.push(filters.dateTo);
      paramCount++;
    }

    if (filterConditions.length > 0) {
      whereClause = `WHERE ${filterConditions.join(' AND ')}`;
    }

    const queryText = `
      SELECT t.*, u.name as user_name, u.phone_number as user_phone,
             COUNT(*) OVER() as total_count
      FROM transactions t
      LEFT JOIN users u ON t.user_id = u.id
      ${whereClause}
      ORDER BY t.created_at DESC
      LIMIT $${paramCount} OFFSET $${paramCount + 1}
    `;

    values.push(limit, offset);

    const result = await query(queryText, values);

    const totalCount = result.rows.length > 0 ? parseInt(result.rows[0].total_count) : 0;

    return {
      transactions: result.rows.map(row => ({
        ...new Transaction(row),
        userName: row.user_name,
        userPhone: row.user_phone,
      })),
      pagination: {
        page,
        limit,
        total: totalCount,
        pages: Math.ceil(totalCount / limit),
      },
    };
  }

  // Convert to JSON
  toJSON() {
    return {
      id: this.id,
      userId: this.userId,
      type: this.type,
      amount: this.amount,
      description: this.description,
      recipientPhone: this.recipientPhone,
      recipientName: this.recipientName,
      status: this.status,
      reference: this.reference,
      metadata: this.metadata,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      completedAt: this.completedAt,
    };
  }
}

module.exports = Transaction;