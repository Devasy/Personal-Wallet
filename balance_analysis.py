import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns
from datetime import datetime
import numpy as np

# Set style for better looking plots
plt.style.use('seaborn-v0_8')
sns.set_palette("husl")

def load_and_process_data(file_path):
    """Load and process the transaction data"""
    # Read the CSV file
    df = pd.read_csv(file_path)
    
    # Convert Date column to datetime
    df['Date'] = pd.to_datetime(df['Date'])
    
    # Filter out closed transactions (IS_CLOSED = TRUE)
    df_filtered = df[df['Is_Closed'] == False].copy()
    
    print(f"Total transactions: {len(df)}")
    print(f"After filtering closed transactions: {len(df_filtered)}")
    print(f"Date range: {df_filtered['Date'].min()} to {df_filtered['Date'].max()}")
    
    return df_filtered

def calculate_balance_over_time(df):
    """Extract balance over time from the actual Balance column in the data"""
    # Sort by date to ensure proper chronological order
    df_sorted = df.sort_values('Date').copy()
    
    # Get the latest balance for each account on each date
    balances = []
    
    # Group by date to get the final balance for each account on each day
    for date, day_transactions in df_sorted.groupby('Date'):
        # Get the last balance for each account on this date
        rbl_transactions = day_transactions[day_transactions['Account'] == 'RBL']
        axis_transactions = day_transactions[day_transactions['Account'] == 'Axis']
        
        # Get the latest balance for each account (last transaction of the day)
        rbl_balance = None
        axis_balance = None
        
        if not rbl_transactions.empty:
            rbl_balance = rbl_transactions.iloc[-1]['Balance']
        
        if not axis_transactions.empty:
            axis_balance = axis_transactions.iloc[-1]['Balance']
        
        # For dates where we have data, store the balances
        if rbl_balance is not None or axis_balance is not None:
            balances.append({
                'Date': date,
                'RBL_Balance': rbl_balance,
                'Axis_Balance': axis_balance,
                'RBL_Had_Transaction': rbl_balance is not None,
                'Axis_Had_Transaction': axis_balance is not None
            })
    
    balance_df = pd.DataFrame(balances)
    
    # Forward fill missing balances (carry forward last known balance)
    balance_df['RBL_Balance'] = balance_df['RBL_Balance'].ffill()
    balance_df['Axis_Balance'] = balance_df['Axis_Balance'].ffill()
    
    # Fill any remaining NaN values with 0 (for the very beginning)
    balance_df['RBL_Balance'] = balance_df['RBL_Balance'].fillna(0)
    balance_df['Axis_Balance'] = balance_df['Axis_Balance'].fillna(0)
    
    # Calculate total balance
    balance_df['Total_Balance'] = balance_df['RBL_Balance'] + balance_df['Axis_Balance']
    
    return balance_df

def create_balance_charts(balance_df):
    """Create the three requested charts"""
    # Create figure with subplots
    fig, axes = plt.subplots(3, 1, figsize=(15, 18))
    fig.suptitle('Account Balance Analysis Over Time', fontsize=16, y=0.98)
    
    # Chart 1: RBL Balance Over Time
    axes[0].plot(balance_df['Date'], balance_df['RBL_Balance'], 
                linewidth=2, marker='o', markersize=3, color='#2E86AB')
    axes[0].set_title('RBL Account Balance Over Time', fontsize=14, pad=20)
    axes[0].set_ylabel('Balance (₹)', fontsize=12)
    axes[0].grid(True, alpha=0.3)
    axes[0].tick_params(axis='x', rotation=45)
    
    # Add value annotations for key points
    min_val = balance_df['RBL_Balance'].min()
    max_val = balance_df['RBL_Balance'].max()
    final_val = balance_df['RBL_Balance'].iloc[-1]
    
    axes[0].annotate(f'Min: ₹{min_val:,.0f}', 
                    xy=(balance_df.loc[balance_df['RBL_Balance'].idxmin(), 'Date'], min_val),
                    xytext=(10, 10), textcoords='offset points',
                    bbox=dict(boxstyle='round,pad=0.3', facecolor='yellow', alpha=0.7),
                    arrowprops=dict(arrowstyle='->', connectionstyle='arc3,rad=0'))
    
    axes[0].annotate(f'Max: ₹{max_val:,.0f}', 
                    xy=(balance_df.loc[balance_df['RBL_Balance'].idxmax(), 'Date'], max_val),
                    xytext=(10, -20), textcoords='offset points',
                    bbox=dict(boxstyle='round,pad=0.3', facecolor='lightgreen', alpha=0.7),
                    arrowprops=dict(arrowstyle='->', connectionstyle='arc3,rad=0'))
    
    # Chart 2: Axis Balance Over Time
    axes[1].plot(balance_df['Date'], balance_df['Axis_Balance'], 
                linewidth=2, marker='o', markersize=3, color='#A23B72')
    axes[1].set_title('Axis Account Balance Over Time', fontsize=14, pad=20)
    axes[1].set_ylabel('Balance (₹)', fontsize=12)
    axes[1].grid(True, alpha=0.3)
    axes[1].tick_params(axis='x', rotation=45)
    
    # Add value annotations for key points
    min_val = balance_df['Axis_Balance'].min()
    max_val = balance_df['Axis_Balance'].max()
    
    axes[1].annotate(f'Min: ₹{min_val:,.0f}', 
                    xy=(balance_df.loc[balance_df['Axis_Balance'].idxmin(), 'Date'], min_val),
                    xytext=(10, 10), textcoords='offset points',
                    bbox=dict(boxstyle='round,pad=0.3', facecolor='yellow', alpha=0.7),
                    arrowprops=dict(arrowstyle='->', connectionstyle='arc3,rad=0'))
    
    axes[1].annotate(f'Max: ₹{max_val:,.0f}', 
                    xy=(balance_df.loc[balance_df['Axis_Balance'].idxmax(), 'Date'], max_val),
                    xytext=(10, -20), textcoords='offset points',
                    bbox=dict(boxstyle='round,pad=0.3', facecolor='lightgreen', alpha=0.7),
                    arrowprops=dict(arrowstyle='->', connectionstyle='arc3,rad=0'))
    
    # Chart 3: Net Total Balance Over Time
    axes[2].plot(balance_df['Date'], balance_df['Total_Balance'], 
                linewidth=2, marker='o', markersize=3, color='#F18F01')
    axes[2].fill_between(balance_df['Date'], balance_df['Total_Balance'], 
                        alpha=0.3, color='#F18F01')
    axes[2].set_title('Net Total Balance Over Time', fontsize=14, pad=20)
    axes[2].set_ylabel('Total Balance (₹)', fontsize=12)
    axes[2].set_xlabel('Date', fontsize=12)
    axes[2].grid(True, alpha=0.3)
    axes[2].tick_params(axis='x', rotation=45)
    
    # Add value annotations for key points
    min_val = balance_df['Total_Balance'].min()
    max_val = balance_df['Total_Balance'].max()
    final_val = balance_df['Total_Balance'].iloc[-1]
    
    axes[2].annotate(f'Min: ₹{min_val:,.0f}', 
                    xy=(balance_df.loc[balance_df['Total_Balance'].idxmin(), 'Date'], min_val),
                    xytext=(10, 10), textcoords='offset points',
                    bbox=dict(boxstyle='round,pad=0.3', facecolor='yellow', alpha=0.7),
                    arrowprops=dict(arrowstyle='->', connectionstyle='arc3,rad=0'))
    
    axes[2].annotate(f'Max: ₹{max_val:,.0f}', 
                    xy=(balance_df.loc[balance_df['Total_Balance'].idxmax(), 'Date'], max_val),
                    xytext=(10, -20), textcoords='offset points',
                    bbox=dict(boxstyle='round,pad=0.3', facecolor='lightgreen', alpha=0.7),
                    arrowprops=dict(arrowstyle='->', connectionstyle='arc3,rad=0'))
    
    axes[2].annotate(f'Current: ₹{final_val:,.0f}', 
                    xy=(balance_df['Date'].iloc[-1], final_val),
                    xytext=(-50, 20), textcoords='offset points',
                    bbox=dict(boxstyle='round,pad=0.3', facecolor='lightblue', alpha=0.7),
                    arrowprops=dict(arrowstyle='->', connectionstyle='arc3,rad=0'))
    
    # Adjust layout to prevent overlap
    plt.tight_layout()
    plt.subplots_adjust(top=0.95)
    
    # Save the chart
    plt.savefig('balance_analysis_charts.png', dpi=300, bbox_inches='tight')
    plt.show()
    
    return fig

def print_summary_statistics(balance_df, original_df):
    """Print summary statistics"""
    print("\n" + "="*60)
    print("BALANCE ANALYSIS SUMMARY")
    print("="*60)
    
    print(f"\nAnalysis Period: {balance_df['Date'].min().strftime('%Y-%m-%d')} to {balance_df['Date'].max().strftime('%Y-%m-%d')}")
    print(f"Total Days Analyzed: {len(balance_df)}")
    
    print("\nRBL Account:")
    print(f"  Current Balance: ₹{balance_df['RBL_Balance'].iloc[-1]:,.2f}")
    print(f"  Highest Balance: ₹{balance_df['RBL_Balance'].max():,.2f}")
    print(f"  Lowest Balance: ₹{balance_df['RBL_Balance'].min():,.2f}")
    print(f"  Average Balance: ₹{balance_df['RBL_Balance'].mean():,.2f}")
    
    print("\nAxis Account:")
    print(f"  Current Balance: ₹{balance_df['Axis_Balance'].iloc[-1]:,.2f}")
    print(f"  Highest Balance: ₹{balance_df['Axis_Balance'].max():,.2f}")
    print(f"  Lowest Balance: ₹{balance_df['Axis_Balance'].min():,.2f}")
    print(f"  Average Balance: ₹{balance_df['Axis_Balance'].mean():,.2f}")
    
    print("\nTotal Net Balance:")
    print(f"  Current Total: ₹{balance_df['Total_Balance'].iloc[-1]:,.2f}")
    print(f"  Highest Total: ₹{balance_df['Total_Balance'].max():,.2f}")
    print(f"  Lowest Total: ₹{balance_df['Total_Balance'].min():,.2f}")
    print(f"  Average Total: ₹{balance_df['Total_Balance'].mean():,.2f}")
    
    # Transaction summary
    closed_transactions = len(original_df[original_df['Is_Closed'] == True])
    print(f"\nTransaction Summary:")
    print(f"  Total Transactions: {len(original_df)}")
    print(f"  Active Transactions: {len(original_df[original_df['Is_Closed'] == False])}")
    print(f"  Closed Transactions (excluded): {closed_transactions}")

def main():
    # File path
    file_path = r'labeled pw data.csv'
    
    print("Loading and processing transaction data...")
    
    # Load original data to show stats
    original_df = pd.read_csv(file_path)
    
    # Load and process data (filtering closed transactions)
    df = load_and_process_data(file_path)
    
    print("\nCalculating balance over time...")
    balance_df = calculate_balance_over_time(df)
    
    print("\nCreating charts...")
    create_balance_charts(balance_df)
    
    print_summary_statistics(balance_df, original_df)
    
    print(f"\nCharts saved as 'balance_analysis_charts.png'")
    print("Analysis complete!")

if __name__ == "__main__":
    main()
