import pandas as pd

def analyze_and_remove_closed_transactions(input_file, output_file):
    """
    Analyze closed transactions and remove them from the dataset.
    Calculate the net difference to see if they cancel out.
    """
    
    # Read the processed CSV file
    df = pd.read_csv(input_file)
    
    print(f"Original processed data has {len(df)} rows")
    
    # Find all closed transactions
    closed_transactions = df[df['Is_Closed'] == True].copy()
    open_transactions = df[df['Is_Closed'] == False].copy()
    
    print(f"\nClosed transactions: {len(closed_transactions)}")
    print(f"Open transactions: {len(open_transactions)}")
    
    if len(closed_transactions) > 0:
        print("\n=== CLOSED TRANSACTIONS ANALYSIS ===")
        
        # Group by account to see the impact per account
        closed_by_account = closed_transactions.groupby('Account')['Amount'].sum()
        print("\nNet amount per account from closed transactions:")
        for account, amount in closed_by_account.items():
            print(f"{account}: ₹{amount:,.2f}")
        
        # Calculate total net difference
        total_difference = closed_transactions['Amount'].sum()
        print(f"\nTotal net difference from all closed transactions: ₹{total_difference:,.2f}")
        
        if abs(total_difference) < 0.01:  # Considering floating point precision
            print("✅ Closed transactions CANCEL OUT perfectly!")
        else:
            print(f"⚠️  Closed transactions DO NOT cancel out. Difference: ₹{total_difference:,.2f}")
        
        # Show some examples of closed transactions
        print("\n=== SAMPLE CLOSED TRANSACTIONS ===")
        print(closed_transactions[['Date', 'Account', 'Amount', 'Description', 'Category']].head(10).to_string())
        
        # Group closed transactions by Group_ID to see pairs
        if 'Group_ID' in closed_transactions.columns:
            grouped_closed = closed_transactions.groupby('Group_ID').agg({
                'Amount': 'sum',
                'Account': 'count',
                'Description': 'first'
            }).rename(columns={'Account': 'Count'})
            
            non_zero_groups = grouped_closed[abs(grouped_closed['Amount']) > 0.01]
            if len(non_zero_groups) > 0:
                print(f"\n=== GROUPS THAT DON'T CANCEL OUT ===")
                print(non_zero_groups.to_string())
    
    # Remove closed transactions
    final_df = open_transactions.copy()
    
    print(f"\n=== FINAL RESULT ===")
    print(f"Removed {len(closed_transactions)} closed transactions")
    print(f"Final dataset: {len(final_df)} transactions")
    
    # Save the updated file
    final_df.to_csv(output_file, index=False)
    print(f"Updated file saved as: {output_file}")
    
    return final_df, closed_transactions, total_difference

if __name__ == "__main__":
    input_file = "processed_pw_data.csv"
    output_file = "processed_pw_data.csv"  # Overwrite the same file
    
    final_df, closed_df, difference = analyze_and_remove_closed_transactions(input_file, output_file)
