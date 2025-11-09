const { query, getClient } = require('../config/database');
const bcrypt = require('bcryptjs');
const { v4: uuidv4 } = require('uuid');

class User {
  constructor(data) {
    this.id = data.id;
    this.name = data.name;
    this.phoneNumber = data.phone_number;
    this.email = data.email || '';
    this.passwordHash = data.password_hash;
    this.role = data.role || 'user';
    this.balance = parseFloat(data.balance) || 0;
    this.isVerified = data.is_verified || false;
    this.isActive = data.is_active !== false;
    this.createdAt = data.created_at;
    this.updatedAt = data.updated_at;
    this.lastLoginAt = data.last_login_at;
  }

  // Create a new user
  static async create(userData) {
    const { name, phoneNumber, email, password, role = 'user' } = userData;

    // Hash password
    const saltRounds = 12;
    const passwordHash = await bcrypt.hash(password, saltRounds);

    const id = uuidv4();
    const now = new Date();

    const queryText = `
      INSERT INTO users (id, name, phone_number, email, password_hash, role, balance, is_verified, is_active, created_at, updated_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    `;

    const values = [
      id,
      name,
      phoneNumber,
      email || null,
      passwordHash,
      role,
      0, // initial balance
      false, // not verified initially
      true, // active by default
      now,
      now,
    ];

    const client = await getClient();
    try {
      const [result] = await client.execute(queryText, values);
      // Get the inserted user
      const selectQuery = 'SELECT * FROM users WHERE id = ?';
      const [userResult] = await client.execute(selectQuery, [id]);
      return new User(userResult[0]);
    } finally {
      client.release();
    }
  }

  // Find user by ID
  static async findById(id) {
    const queryText = 'SELECT * FROM users WHERE id = ? AND is_active = true';
    const result = await query(queryText, [id]);

    if (result.rows.length === 0) {
      return null;
    }

    return new User(result.rows[0]);
  }

  // Find user by phone number
  static async findByPhoneNumber(phoneNumber) {
    const queryText = 'SELECT * FROM users WHERE phone_number = ? AND is_active = true';
    const result = await query(queryText, [phoneNumber]);

    if (result.rows.length === 0) {
      return null;
    }

    return new User(result.rows[0]);
  }

  // Find user by email
  static async findByEmail(email) {
    const queryText = 'SELECT * FROM users WHERE email = ? AND is_active = true';
    const result = await query(queryText, [email]);

    if (result.rows.length === 0) {
      return null;
    }

    return new User(result.rows[0]);
  }

  // Update user
  async update(updateData) {
    const fields = [];
    const values = [];
    let paramCount = 1;

    Object.keys(updateData).forEach(key => {
      if (updateData[key] !== undefined) {
        // Convert camelCase to snake_case for database
        const dbKey = key.replace(/[A-Z]/g, letter => `_${letter.toLowerCase()}`);
        fields.push(`${dbKey} = $${paramCount}`);
        values.push(updateData[key]);
        paramCount++;
      }
    });

    if (fields.length === 0) return this;

    values.push(this.id); // Add ID at the end

    const queryText = `
      UPDATE users
      SET ${fields.join(', ')}, updated_at = NOW()
      WHERE id = ?
    `;

    values.push(this.id); // Add ID at the end

    const client = await getClient();
    try {
      await client.execute(queryText, values);
      // Get updated user
      const selectQuery = 'SELECT * FROM users WHERE id = ?';
      const [result] = await client.execute(selectQuery, [this.id]);
      Object.assign(this, result[0]);
      return this;
    } finally {
      client.release();
    }
  }

  // Update last login
  async updateLastLogin() {
    const queryText = 'UPDATE users SET last_login_at = NOW() WHERE id = ?';
    await query(queryText, [this.id]);
    this.lastLoginAt = new Date();
  }

  // Update balance
  async updateBalance(newBalance) {
    const queryText = 'UPDATE users SET balance = ?, updated_at = NOW() WHERE id = ?';
    await query(queryText, [newBalance, this.id]);
    this.balance = parseFloat(newBalance);
    return this;
  }

  // Add to balance
  async addToBalance(amount) {
    const newBalance = this.balance + amount;
    return this.updateBalance(newBalance);
  }

  // Subtract from balance
  async subtractFromBalance(amount) {
    if (this.balance < amount) {
      throw new Error('Insufficient balance');
    }
    const newBalance = this.balance - amount;
    return this.updateBalance(newBalance);
  }

  // Verify password
  async verifyPassword(password) {
    return bcrypt.compare(password, this.passwordHash);
  }

  // Soft delete
  async deactivate() {
    const queryText = 'UPDATE users SET is_active = false, updated_at = NOW() WHERE id = ?';
    await query(queryText, [this.id]);
    this.isActive = false;
  }

  // Get user statistics
  static async getStats() {
    const queryText = `
      SELECT
        COUNT(*) as total_users,
        COUNT(CASE WHEN role = 'agent' THEN 1 END) as total_agents,
        COUNT(CASE WHEN role = 'admin' THEN 1 END) as total_admins,
        COUNT(CASE WHEN is_verified = true THEN 1 END) as verified_users,
        AVG(balance) as average_balance,
        SUM(balance) as total_balance
      FROM users
      WHERE is_active = true
    `;

    const result = await query(queryText);
    return result.rows[0];
  }

  // Get users with pagination
  static async getUsers(page = 1, limit = 20, filters = {}) {
    const offset = (page - 1) * limit;
    let whereClause = 'WHERE is_active = true';
    const values = [];
    let paramCount = 1;

    if (filters.role) {
      whereClause += ` AND role = $${paramCount}`;
      values.push(filters.role);
      paramCount++;
    }

    if (filters.isVerified !== undefined) {
      whereClause += ` AND is_verified = $${paramCount}`;
      values.push(filters.isVerified);
      paramCount++;
    }

    if (filters.search) {
      whereClause += ` AND (name ILIKE $${paramCount} OR phone_number ILIKE $${paramCount + 1} OR email ILIKE $${paramCount + 2})`;
      values.push(`%${filters.search}%`, `%${filters.search}%`, `%${filters.search}%`);
      paramCount += 3;
    }

    const queryText = `
      SELECT *, COUNT(*) OVER() as total_count
      FROM users
      ${whereClause}
      ORDER BY created_at DESC
      LIMIT ? OFFSET ?
    `;

    values.push(limit, offset);

    const result = await query(queryText, values);

    const totalCount = result.rows.length > 0 ? parseInt(result.rows[0].total_count) : 0;

    return {
      users: result.rows.map(row => new User(row)),
      pagination: {
        page,
        limit,
        total: totalCount,
        pages: Math.ceil(totalCount / limit),
      },
    };
  }

  // Convert to JSON (exclude sensitive data)
  toJSON() {
    return {
      id: this.id,
      name: this.name,
      phoneNumber: this.phoneNumber,
      email: this.email,
      role: this.role,
      balance: this.balance,
      isVerified: this.isVerified,
      isActive: this.isActive,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      lastLoginAt: this.lastLoginAt,
    };
  }
}

module.exports = User;