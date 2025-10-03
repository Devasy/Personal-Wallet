import pandas as pd
from datetime import datetime

def process_wallet_data(input_file, output_file):
    """
    Process the wallet CSV data according to requirements:
    1. Remove debit/credit column and add +/- signs to amount column
    2. Filter out transfer transactions
    3. Add initial balance for both accounts as income transactions
    """
    
    # Read the CSV file
    df = pd.read_csv(input_file)
    
    print(f"Original data has {len(df)} rows")
    
    # Calculate initial balances based on the first transaction for each account
    # For Axis: first transaction shows balance 5612.24 after debit of 1, so initial = 5612.24 + 1 = 5613.24
    # For RBL: first transaction shows balance 26347 after credit of 8903, so initial = 26347 - 8903 = 17444
    
    axis_first_row = df[df['Account'] == 'Axis'].iloc[0]
    rbl_first_row = df[df['Account'] == 'RBL'].iloc[0]
    
    if axis_first_row['Type'] == 'debit':
        axis_initial_balance = axis_first_row['Balance'] + axis_first_row['Amount']
    else:
        axis_initial_balance = axis_first_row['Balance'] - axis_first_row['Amount']
    
    if rbl_first_row['Type'] == 'debit':
        rbl_initial_balance = rbl_first_row['Balance'] + rbl_first_row['Amount']
    else:
        rbl_initial_balance = rbl_first_row['Balance'] - rbl_first_row['Amount']
    
    print(f"Calculated initial balances - Axis: {axis_initial_balance}, RBL: {rbl_initial_balance}")
    
    # Filter out transfer transactions
    df_filtered = df[df['Category'] != 'Transfer'].copy()
    print(f"After filtering transfers: {len(df_filtered)} rows")
    
    # Convert amount column based on debit/credit type
    df_filtered['Amount'] = df_filtered.apply(
        lambda row: -row['Amount'] if row['Type'] == 'debit' else row['Amount'], 
        axis=1
    )
    
    # Remove the Type column
    df_filtered = df_filtered.drop('Type', axis=1)
    
    # Get the earliest date to add initial balance before it
    earliest_date = pd.to_datetime(df['Date']).min()
    initial_date = (earliest_date - pd.Timedelta(days=1)).strftime('%Y-%m-%d')
    
    # Create initial balance rows
    axis_initial_row = {
        'Date': initial_date,
        'Account': 'Axis',
        'Amount': axis_initial_balance,
        'Description': 'Initial Balance',
        'Category': 'Income',
        'For_Whom': 'Self',
        'Balance': axis_initial_balance,
        'Is_Closed': False,
        'Group_ID': '',
        'UPI_Type': '',
        'UPI_Recipient': ''
    }
    
    rbl_initial_row = {
        'Date': initial_date,
        'Account': 'RBL',
        'Amount': rbl_initial_balance,
        'Description': 'Initial Balance',
        'Category': 'Income',
        'For_Whom': 'Self',
        'Balance': rbl_initial_balance,
        'Is_Closed': False,
        'Group_ID': '',
        'UPI_Type': '',
        'UPI_Recipient': ''
    }
    
    # Convert to DataFrame and concatenate
    initial_df = pd.DataFrame([axis_initial_row, rbl_initial_row])
    
    # Combine initial balance rows with filtered data
    final_df = pd.concat([initial_df, df_filtered], ignore_index=True)
    
    # Sort by date and account
    final_df['Date'] = pd.to_datetime(final_df['Date'])
    final_df = final_df.sort_values(['Date', 'Account']).reset_index(drop=True)
    final_df['Date'] = final_df['Date'].dt.strftime('%Y-%m-%d')
    
    print(f"Final processed data has {len(final_df)} rows")
    
    # Save to new CSV file
    final_df.to_csv(output_file, index=False)
    
    # Print summary
    print(f"\nProcessing complete!")
    print(f"Input file: {input_file}")
    print(f"Output file: {output_file}")
    print(f"Removed {len(df) - len(df_filtered)} transfer transactions")
    print(f"Added 2 initial balance transactions")
    print(f"Final dataset: {len(final_df)} transactions")
    
    # Show sample of processed data
    print("\nFirst 10 rows of processed data:")
    print(final_df.head(10).to_string())
    
    return final_df

if __name__ == "__main__":
    input_file = "labeled pw data.csv"
    output_file = "processed_pw_data.csv"
    
    processed_df = process_wallet_data(input_file, output_file)
