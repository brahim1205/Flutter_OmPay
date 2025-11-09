const mysql = require('mysql2/promise');
const Redis = require('redis');
const { logger } = require('../utils/logger');

// Parse DATABASE_URL
const databaseUrl = process.env.DATABASE_URL;
if (!databaseUrl) {
  throw new Error('DATABASE_URL environment variable is not set');
}

const dbUrl = new URL(databaseUrl);
const dbConfig = {
  host: dbUrl.hostname,
  port: parseInt(dbUrl.port) || 3306,
  database: dbUrl.pathname.substring(1), // Remove leading slash
  user: dbUrl.username,
  password: dbUrl.password,
  connectionLimit: 20,
  acquireTimeout: 60000,
  connectTimeout: 60000,
};

// MySQL connection pool
let pool = null;

// Redis connection
let redisClient = null;

async function connectDB() {
  try {
    // Create MySQL connection pool
    pool = mysql.createPool(dbConfig);

    // Test MySQL connection
    const connection = await pool.getConnection();
    logger.info('MySQL connected successfully');
    connection.release();
  } catch (error) {
    logger.error('MySQL connection failed:', error);
    throw error;
  }
}

async function connectRedis() {
  try {
    redisClient = Redis.createClient({
      host: process.env.REDIS_HOST,
      port: process.env.REDIS_PORT,
      password: process.env.REDIS_PASSWORD || undefined,
    });

    redisClient.on('error', (err) => {
      logger.error('Redis Client Error:', err);
    });

    redisClient.on('connect', () => {
      logger.info('Redis connected successfully');
    });

    await redisClient.connect();
  } catch (error) {
    logger.error('Redis connection failed:', error);
    throw error;
  }
}

async function disconnectDB() {
  try {
    if (pool) {
      await pool.end();
      logger.info('MySQL disconnected');
    }
  } catch (error) {
    logger.error('Error disconnecting from MySQL:', error);
  }
}

async function disconnectRedis() {
  try {
    if (redisClient) {
      await redisClient.disconnect();
      logger.info('Redis disconnected');
    }
  } catch (error) {
    logger.error('Error disconnecting from Redis:', error);
  }
}

// Query helper functions
async function query(text, params) {
  const start = Date.now();
  try {
    const [rows, fields] = await pool.execute(text, params);
    const duration = Date.now() - start;
    logger.debug(`Executed query: ${text} - Duration: ${duration}ms`);
    return { rows, fields };
  } catch (error) {
    logger.error(`Query error: ${text}`, error);
    throw error;
  }
}

async function getClient() {
  // For MySQL, we get a connection from the pool
  const connection = await pool.getConnection();

  // Set a timeout of 5 seconds, after which we will log this connection's last query
  const timeout = setTimeout(() => {
    logger.error('A connection has been checked out for more than 5 seconds!');
    logger.error(`The last executed query on this connection was: ${connection.lastQuery}`);
  }, 5000);

  // Monkey patch the execute method to keep track of the last query executed
  const originalExecute = connection.execute;
  connection.execute = (...args) => {
    connection.lastQuery = args;
    return originalExecute.apply(connection, args);
  };

  // Override release to clear timeout and restore original method
  const originalRelease = connection.release;
  connection.release = () => {
    clearTimeout(timeout);
    connection.execute = originalExecute;
    connection.release = originalRelease;
    return originalRelease.apply(connection);
  };

  return connection;
}

// Redis helper functions
async function setCache(key, value, expireInSeconds = null) {
  try {
    if (expireInSeconds) {
      await redisClient.setEx(key, expireInSeconds, JSON.stringify(value));
    } else {
      await redisClient.set(key, JSON.stringify(value));
    }
  } catch (error) {
    logger.error(`Redis set error for key ${key}:`, error);
  }
}

async function getCache(key) {
  try {
    const value = await redisClient.get(key);
    return value ? JSON.parse(value) : null;
  } catch (error) {
    logger.error(`Redis get error for key ${key}:`, error);
    return null;
  }
}

async function deleteCache(key) {
  try {
    await redisClient.del(key);
  } catch (error) {
    logger.error(`Redis delete error for key ${key}:`, error);
  }
}

async function existsCache(key) {
  try {
    const result = await redisClient.exists(key);
    return result === 1;
  } catch (error) {
    logger.error(`Redis exists error for key ${key}:`, error);
    return false;
  }
}

module.exports = {
  pool,
  redisClient,
  connectDB,
  connectRedis,
  disconnectDB,
  disconnectRedis,
  query,
  getClient,
  setCache,
  getCache,
  deleteCache,
  existsCache,
};