# Personal Wallet - Sample Data Files

This folder contains sample CSV files that you can use to:
1. Test the import functionality
2. Populate the app with realistic data for screenshots
3. Understand the CSV format for bulk imports

## Files Included

### 1. sample_transactions.csv
Contains 50 sample transactions with:
- Various categories (Food, Transport, Shopping, etc.)
- Different account types (Bank, Credit Card, Wallets)
- Realistic Indian spending patterns
- Mix of expenses and income
- Date range: October 2024

### 2. sample_accounts.csv
Contains 7 sample accounts:
- HDFC Savings (Bank Account)
- ICICI Credit Card
- Paytm Wallet
- Amazon Pay
- Google Pay
- Zomato Pay
- Cash

### 3. sample_transactions_extended.csv
More detailed transaction file with additional fields for advanced testing

## How To Use

### Import Into Personal Wallet App:

1. Open Personal Wallet app
2. Go to **Settings** → **Import Data**
3. Select the CSV file you want to import
4. Review the data and confirm import

### CSV Format Guidelines:

**For Transactions:**
```
id,description,amount,category,type,account,date,time,forWhom,notes
```

- **id**: Unique identifier (auto-generated if empty)
- **description**: What the transaction was for (required)
- **amount**: Transaction amount in numbers (required)
- **category**: Category name like "Food & Dining", "Transport"
- **type**: Either "expense" or "income"
- **account**: Account name (must match existing account)
- **date**: Format YYYY-MM-DD
- **time**: Format HH:MM:SS
- **forWhom**: Optional - Self, Family, Friends, etc.
- **notes**: Optional additional details

**For Accounts:**
```
account_name,account_type,starting_balance,current_balance,currency,created_date
```

## Tips for Creating Your Own CSV

1. **Use Excel or Google Sheets** - Easier than manual CSV editing
2. **Save as CSV** - Make sure to export/save as .csv format
3. **Match Categories** - Use categories that exist in the app
4. **Date Format** - Stick to YYYY-MM-DD format
5. **Amount Format** - Use numbers only (no currency symbols)
6. **Test Small First** - Import 5-10 transactions first to test

## Sample Categories Available

- Food & Dining
- Transport
- Shopping
- Groceries
- Entertainment
- Utilities
- Healthcare
- Health & Fitness
- Education
- Housing
- Personal Care
- Gifts
- Charity
- Income

## Need Help?

If you have questions about CSV format or importing data, please:
- Check the [README.md](../README.md) for detailed instructions
- Open an issue on GitHub
- Review the sample files for correct format

---

**Note:** These are sample files for demonstration purposes. Amounts and dates are fictional.
