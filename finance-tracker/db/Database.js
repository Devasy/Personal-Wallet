import * as SQLite from 'expo-sqlite';

let db;

const openDatabase = async () => {
    if (!db) {
        db = await SQLite.openDatabaseAsync('finance.db');
    }
    return db;
};

const setupDatabase = async () => {
    const db = await openDatabase();
    await db.execAsync(
      `CREATE TABLE IF NOT EXISTS transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        account TEXT NOT NULL,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        description TEXT,
        category TEXT,
        for_whom TEXT,
        balance REAL,
        is_closed INTEGER,
        group_id TEXT,
        upi_type TEXT,
        upi_recipient TEXT
      );`
    );
    console.log('Database and table created successfully.');
};

const getTransactions = async () => {
    const db = await openDatabase();
    const allRows = await db.getAllAsync('SELECT * FROM transactions ORDER BY date DESC;');
    return allRows;
};

const addTransaction = async (transaction) => {
    const db = await openDatabase();
    const { date, account, type, amount, description, category, for_whom, balance, is_closed, group_id, upi_type, upi_recipient } = transaction;
    const result = await db.runAsync(
        'INSERT INTO transactions (date, account, type, amount, description, category, for_whom, balance, is_closed, group_id, upi_type, upi_recipient) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?);',
        [date, account, type, amount, description, category, for_whom, balance, is_closed ? 1 : 0, group_id, upi_type, upi_recipient]
    );
    console.log('Transaction added with ID: ', result.lastInsertRowId);
    return result;
};

const updateTransaction = async (id, transaction) => {
    const db = await openDatabase();
    const { date, account, type, amount, description, category, for_whom, balance, is_closed, group_id, upi_type, upi_recipient } = transaction;
    const result = await db.runAsync(
        'UPDATE transactions SET date = ?, account = ?, type = ?, amount = ?, description = ?, category = ?, for_whom = ?, balance = ?, is_closed = ?, group_id = ?, upi_type = ?, upi_recipient = ? WHERE id = ?;',
        [date, account, type, amount, description, category, for_whom, balance, is_closed ? 1 : 0, group_id, upi_type, upi_recipient, id]
    );
    console.log('Transaction updated successfully');
    return result;
};

const deleteTransaction = async (id) => {
    const db = await openDatabase();
    const result = await db.runAsync('DELETE FROM transactions WHERE id = ?;', [id]);
    console.log('Transaction deleted successfully');
    return result;
};

const getTransactionById = async (id) => {
    const db = await openDatabase();
    const transaction = await db.getFirstAsync('SELECT * FROM transactions WHERE id = ?;', [id]);
    return transaction;
};

const clearAllTransactions = async () => {
    const db = await openDatabase();
    const result = await db.runAsync('DELETE FROM transactions;');
    console.log('All transactions deleted successfully');
    return result;
};

export {
    openDatabase,
    setupDatabase,
    getTransactions,
    getTransactionById,
    addTransaction,
    updateTransaction,
    deleteTransaction,
    clearAllTransactions
};
