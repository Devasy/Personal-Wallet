import * as SQLite from 'expo-sqlite';

const db = SQLite.openDatabase('finance.db');

const setupDatabase = () => {
  db.transaction(tx => {
    tx.executeSql(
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
      );`,
      [],
      () => console.log('Database and table created successfully.'),
      error => console.log('Error creating table: ', error)
    );
  });
};

const getTransactions = (setTransactions) => {
    db.transaction(tx => {
        tx.executeSql(
            'SELECT * FROM transactions ORDER BY date DESC;',
            [],
            (_, { rows: { _array } }) => setTransactions(_array),
            (_, error) => console.log('Error fetching transactions: ', error)
        );
    });
};

const addTransaction = (transaction, successCallback) => {
    const { date, account, type, amount, description, category, for_whom, balance, is_closed, group_id, upi_type, upi_recipient } = transaction;
    db.transaction(tx => {
        tx.executeSql(
            'INSERT INTO transactions (date, account, type, amount, description, category, for_whom, balance, is_closed, group_id, upi_type, upi_recipient) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?);',
            [date, account, type, amount, description, category, for_whom, balance, is_closed ? 1 : 0, group_id, upi_type, upi_recipient],
            (_, { insertId }) => {
                console.log('Transaction added with ID: ', insertId);
                if (successCallback) successCallback();
            },
            (_, error) => console.log('Error adding transaction: ', error)
        );
    });
};

const updateTransaction = (id, transaction, successCallback) => {
    const { date, account, type, amount, description, category, for_whom, balance, is_closed, group_id, upi_type, upi_recipient } = transaction;
    db.transaction(tx => {
        tx.executeSql(
            'UPDATE transactions SET date = ?, account = ?, type = ?, amount = ?, description = ?, category = ?, for_whom = ?, balance = ?, is_closed = ?, group_id = ?, upi_type = ?, upi_recipient = ? WHERE id = ?;',
            [date, account, type, amount, description, category, for_whom, balance, is_closed ? 1 : 0, group_id, upi_type, upi_recipient, id],
            () => {
                console.log('Transaction updated successfully');
                if (successCallback) successCallback();
            },
            (_, error) => console.log('Error updating transaction: ', error)
        );
    });
};

const deleteTransaction = (id, successCallback) => {
    db.transaction(tx => {
        tx.executeSql(
            'DELETE FROM transactions WHERE id = ?;',
            [id],
            () => {
                console.log('Transaction deleted successfully');
                if (successCallback) successCallback();
            },
            (_, error) => console.log('Error deleting transaction: ', error)
        );
    });
};

const getTransactionById = (id, setTransaction) => {
    db.transaction(tx => {
        tx.executeSql(
            'SELECT * FROM transactions WHERE id = ?;',
            [id],
            (_, { rows: { _array } }) => {
                if (_array.length > 0) {
                    setTransaction(_array[0]);
                }
            },
            (_, error) => console.log('Error fetching transaction by ID: ', error)
        );
    });
};

const clearAllTransactions = (successCallback) => {
    db.transaction(tx => {
        tx.executeSql(
            'DELETE FROM transactions;',
            [],
            () => {
                console.log('All transactions deleted successfully');
                if (successCallback) successCallback();
            },
            (_, error) => console.log('Error deleting all transactions: ', error)
        );
    });
};

export {
    db,
    setupDatabase,
    getTransactions,
    getTransactionById,
    addTransaction,
    updateTransaction,
    deleteTransaction,
    clearAllTransactions
};
