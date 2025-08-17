import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns
import numpy as np
from datetime import datetime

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

def extract_monthly_income_and_investments(df):
    """Extract monthly income and investment data"""
    
    # Extract income transactions (Category = 'Income', For_Whom = 'Self')
    income_df = df[(df['Category'] == 'Income') & (df['For_Whom'] == 'Self') & (df['Type'] == 'credit')].copy()
    
    # Extract investment transactions (Category = 'Investment', For_Whom = 'Self')
    # For investments, we want debits (money going out) minus credits (returns/dividends coming in)
    investment_df = df[(df['Category'] == 'Investment') & (df['For_Whom'] == 'Self')].copy()
    
    # Add year-month column for grouping
    income_df['YearMonth'] = income_df['Date'].dt.to_period('M')
    investment_df['YearMonth'] = investment_df['Date'].dt.to_period('M')
    
    # Calculate monthly income (sum of all income credits)
    monthly_income = income_df.groupby('YearMonth')['Amount'].sum().reset_index()
    monthly_income.columns = ['YearMonth', 'Income']
    
    # Calculate monthly investments (only debit transactions - money going out for investments)
    # Credit transactions in investment category are returns/dividends, not actual investments
    investment_debits = investment_df[investment_df['Type'] == 'debit'].groupby('YearMonth')['Amount'].sum().reset_index()
    investment_debits.columns = ['YearMonth', 'Actual_Investment']
    
    monthly_investments = investment_debits
    
    # Merge income and investment data
    monthly_data = pd.merge(monthly_income, monthly_investments, on='YearMonth', how='outer')
    monthly_data['Income'] = monthly_data['Income'].fillna(0)
    monthly_data['Actual_Investment'] = monthly_data['Actual_Investment'].fillna(0)
    
    # Calculate expected investments (30% and 40% of income)
    monthly_data['Expected_Investment_30%'] = monthly_data['Income'] * 0.30
    monthly_data['Expected_Investment_40%'] = monthly_data['Income'] * 0.40
    
    # Calculate investment percentage
    monthly_data['Investment_Percentage'] = np.where(
        monthly_data['Income'] > 0,
        (monthly_data['Actual_Investment'] / monthly_data['Income']) * 100,
        0
    )
    
    # Convert YearMonth back to datetime for plotting
    monthly_data['Date'] = monthly_data['YearMonth'].dt.to_timestamp()
    
    return monthly_data, income_df, investment_df

def create_investment_analysis_charts(monthly_data):
    """Create comprehensive investment analysis charts with stepped visualization"""
    
    # Create figure with subplots
    fig, axes = plt.subplots(3, 1, figsize=(15, 20))
    fig.suptitle('Investment Analysis: Expected vs Actual (Stepped Chart)', fontsize=16, y=0.98)
    
    # Prepare data for plotting
    months = monthly_data['Date']
    actual_investment = monthly_data['Actual_Investment']
    expected_30 = monthly_data['Expected_Investment_30%']
    expected_40 = monthly_data['Expected_Investment_40%']
    income = monthly_data['Income']
    investment_pct = monthly_data['Investment_Percentage']
    
    # Chart 1: Expected vs Actual Investment (Stepped Bar Chart)
    x = np.arange(len(months))
    width = 0.25
    
    axes[0].bar(x - width, expected_30, width, label='Expected 30%', alpha=0.7, color='lightcoral')
    axes[0].bar(x, expected_40, width, label='Expected 40%', alpha=0.7, color='lightblue')
    axes[0].bar(x + width, actual_investment, width, label='Actual Investment', alpha=0.8, color='forestgreen')
    
    # Add step lines to show progression
    axes[0].step(x, expected_30, where='mid', linestyle='--', color='red', alpha=0.7, linewidth=2, label='30% Target Line')
    axes[0].step(x, expected_40, where='mid', linestyle='--', color='blue', alpha=0.7, linewidth=2, label='40% Target Line')
    axes[0].step(x, actual_investment, where='mid', linestyle='-', color='darkgreen', linewidth=3, label='Actual Investment Line')
    
    axes[0].set_title('Monthly Investment: Expected vs Actual (Stepped Visualization)', fontsize=14, pad=20)
    axes[0].set_ylabel('Investment Amount (₹)', fontsize=12)
    axes[0].set_xticks(x)
    axes[0].set_xticklabels([d.strftime('%Y-%m') for d in months], rotation=45)
    axes[0].legend()
    axes[0].grid(True, alpha=0.3)
    
    # Add value labels on bars for months with investment
    for i, (a30, a40, actual) in enumerate(zip(expected_30, expected_40, actual_investment)):
        if actual > 0:
            axes[0].text(i + width, actual + 500, f'₹{actual:,.0f}', ha='center', va='bottom', fontsize=9, weight='bold')
        if a30 > 0:
            axes[0].text(i - width, a30 + 300, f'₹{a30:,.0f}', ha='center', va='bottom', fontsize=8, color='red')
    
    # Chart 2: Cumulative Investment vs Cumulative Target (Stepped Chart)
    cumulative_actual = np.cumsum(actual_investment)
    cumulative_30 = np.cumsum(expected_30)
    cumulative_40 = np.cumsum(expected_40)
    
    axes[1].step(months, cumulative_actual, where='post', linewidth=3, color='darkgreen', label='Cumulative Actual')
    axes[1].step(months, cumulative_30, where='post', linewidth=2, linestyle='--', color='orange', label='Cumulative 30% Target')
    axes[1].step(months, cumulative_40, where='post', linewidth=2, linestyle='--', color='red', label='Cumulative 40% Target')
    
    # Fill area between targets
    axes[1].fill_between(months, cumulative_30, cumulative_40, alpha=0.2, color='yellow', label='Target Range', step='post')
    
    axes[1].set_title('Cumulative Investment vs Target (Stepped)', fontsize=14, pad=20)
    axes[1].set_ylabel('Cumulative Investment (₹)', fontsize=12)
    axes[1].tick_params(axis='x', rotation=45)
    axes[1].legend()
    axes[1].grid(True, alpha=0.3)
    
    # Add annotations for gap
    final_actual = cumulative_actual.iloc[-1]
    final_30_target = cumulative_30.iloc[-1]
    gap = final_30_target - final_actual
    
    axes[1].annotate(f'Gap to 30%: ₹{gap:,.0f}', 
                    xy=(months.iloc[-1], final_actual),
                    xytext=(20, 20), textcoords='offset points',
                    bbox=dict(boxstyle='round,pad=0.3', facecolor='yellow', alpha=0.8),
                    arrowprops=dict(arrowstyle='->', connectionstyle='arc3,rad=0'))
    
    # Chart 3: Investment Percentage vs Target (Stepped)
    axes[2].step(months, investment_pct, where='post', linewidth=3, color='darkgreen', label='Actual %')
    axes[2].axhline(y=30, color='orange', linestyle='--', linewidth=2, label='30% Target')
    axes[2].axhline(y=40, color='red', linestyle='--', linewidth=2, label='40% Target')
    axes[2].fill_between(months, 30, 40, alpha=0.2, color='yellow', label='Target Range')
    
    # Add markers for months above target
    above_30 = investment_pct >= 30
    if above_30.any():
        axes[2].scatter(months[above_30], investment_pct[above_30], color='green', s=100, zorder=5, label='Above 30%')
    
    axes[2].set_title('Investment Percentage of Income Over Time (Stepped)', fontsize=14, pad=20)
    axes[2].set_ylabel('Investment Percentage (%)', fontsize=12)
    axes[2].set_xlabel('Date', fontsize=12)
    axes[2].tick_params(axis='x', rotation=45)
    axes[2].legend()
    axes[2].grid(True, alpha=0.3)
    
    # Add annotations for months where target was met
    for i, (date, pct) in enumerate(zip(months, investment_pct)):
        if pct >= 30:
            color = 'green' if pct >= 40 else 'orange'
            axes[2].annotate(f'{pct:.1f}%', xy=(date, pct), xytext=(5, 5), 
                           textcoords='offset points', fontsize=9, color=color, weight='bold')
    
    # Adjust layout
    plt.tight_layout()
    plt.subplots_adjust(top=0.95)
    
    # Save the chart
    plt.savefig('investment_analysis_stepped_charts.png', dpi=300, bbox_inches='tight')
    plt.show()
    
    return fig

def print_investment_summary(monthly_data, income_df, investment_df):
    """Print detailed investment analysis summary"""
    
    print("\n" + "="*70)
    print("INVESTMENT ANALYSIS SUMMARY")
    print("="*70)
    
    # Overall statistics
    total_income = monthly_data['Income'].sum()
    total_investment = monthly_data['Actual_Investment'].sum()
    overall_investment_pct = (total_investment / total_income * 100) if total_income > 0 else 0
    
    print(f"\n📊 OVERALL STATISTICS:")
    print(f"   Total Income: ₹{total_income:,.2f}")
    print(f"   Total Investment (Debits Only): ₹{total_investment:,.2f}")
    print(f"   Overall Investment Rate: {overall_investment_pct:.1f}%")
    print(f"   Target Range: 30% - 40%")
    
    # Check if meeting targets
    if overall_investment_pct >= 40:
        print("   ✅ EXCELLENT! You're exceeding the 40% target")
    elif overall_investment_pct >= 30:
        print("   ✅ GOOD! You're meeting the 30% target")
    else:
        print("   ⚠️  BELOW TARGET! Consider increasing investments")
    
    # Monthly breakdown
    print(f"\n📅 MONTHLY BREAKDOWN:")
    months_with_income = monthly_data[monthly_data['Income'] > 0]
    
    for _, row in months_with_income.iterrows():
        month_str = row['Date'].strftime('%Y-%m')
        income = row['Income']
        investment = row['Actual_Investment']
        pct = row['Investment_Percentage']
        expected_30 = row['Expected_Investment_30%']
        expected_40 = row['Expected_Investment_40%']
        
        status = "🟢" if pct >= 40 else "🟡" if pct >= 30 else "🔴"
        
        print(f"   {month_str}: Income ₹{income:>8,.0f} | Investment ₹{investment:>8,.0f} ({pct:>5.1f}%) {status}")
        if investment < expected_30:
            shortfall_30 = expected_30 - investment
            shortfall_40 = expected_40 - investment
            print(f"             Shortfall from 30%: ₹{shortfall_30:>8,.0f} | from 40%: ₹{shortfall_40:>8,.0f}")
    
    # Investment breakdown by type
    print(f"\n💰 INVESTMENT DETAILS:")
    
    # Only look at debit transactions for actual investments
    investment_debits = investment_df[investment_df['Type'] == 'debit']
    investment_credits = investment_df[investment_df['Type'] == 'credit']
    
    # Group investment transactions by description patterns
    investment_patterns = {
        'Mutual Funds/Groww': investment_debits[investment_debits['Description'].str.contains('Groww|ICCL-Groww', case=False, na=False)],
        'NPS': investment_debits[investment_debits['Description'].str.contains('NPS', case=False, na=False)],
        'SIP/ACH': investment_debits[investment_debits['Description'].str.contains('Indian Clearing Corp|ACH-DR', case=False, na=False)],
        'Other Investments': investment_debits[~investment_debits['Description'].str.contains('Groww|ICCL-Groww|NPS|Indian Clearing Corp|ACH-DR', case=False, na=False)]
    }
    
    for category, transactions in investment_patterns.items():
        if not transactions.empty:
            amount = transactions['Amount'].sum()
            count = len(transactions)
            print(f"   {category}: ₹{amount:>10,.2f} ({count} transactions)")
    
    # Show returns/dividends separately
    if not investment_credits.empty:
        returns_amount = investment_credits['Amount'].sum()
        returns_count = len(investment_credits)
        print(f"   Returns/Dividends: +₹{returns_amount:>7,.2f} ({returns_count} transactions) [Not counted in investment total]")
    
    # Recommendations based on salary of 53k
    avg_salary = 53000  # User confirmed salary
    print(f"\n💡 RECOMMENDATIONS (Based on ₹53,000 salary):")
    target_30_monthly = avg_salary * 0.30
    target_40_monthly = avg_salary * 0.40
    current_avg_investment = monthly_data[monthly_data['Income'] > 0]['Actual_Investment'].mean()
    
    if overall_investment_pct < 30:
        increase_needed = target_30_monthly - current_avg_investment
        print(f"   • Target for 30%: ₹{target_30_monthly:,.0f}/month")
        print(f"   • Current average: ₹{current_avg_investment:,.0f}/month")
        print(f"   • Increase needed: ₹{increase_needed:,.0f}/month")
        print(f"   • Consider setting up automatic SIPs for consistent investing")
        print(f"   • Review and optimize expense categories to free up more funds")
    elif overall_investment_pct < 40:
        increase_needed = target_40_monthly - current_avg_investment
        print(f"   • Good progress! You're meeting 30% target")
        print(f"   • Target for 40%: ₹{target_40_monthly:,.0f}/month")
        print(f"   • Current average: ₹{current_avg_investment:,.0f}/month")
        print(f"   • Increase needed for 40%: ₹{increase_needed:,.0f}/month")
        print(f"   • Diversify across equity, debt, and other asset classes")
    else:
        print(f"   • Excellent investment discipline! 🎉")
        print(f"   • You're exceeding the 40% target")
        print(f"   • Consider reviewing asset allocation for optimal returns")
        print(f"   • Look into tax-saving investment options if not already done")

def main():
    # File path
    file_path = r'labeled pw data.csv'
    
    print("Loading and processing transaction data...")
    df = load_and_process_data(file_path)
    
    print("\nExtracting monthly income and investment data...")
    monthly_data, income_df, investment_df = extract_monthly_income_and_investments(df)
    
    print(f"Found income data for {len(monthly_data[monthly_data['Income'] > 0])} months")
    print(f"Found investment data for {len(monthly_data[monthly_data['Actual_Investment'] > 0])} months")
    
    print("\nCreating investment analysis charts...")
    create_investment_analysis_charts(monthly_data)
    
    print_investment_summary(monthly_data, income_df, investment_df)
    
    print(f"\n📈 Charts saved as 'investment_analysis_stepped_charts.png'")
    print("Investment analysis complete!")

if __name__ == "__main__":
    main()
