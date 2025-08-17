import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns
import numpy as np
import plotly.express as px
import plotly.graph_objects as go
from plotly.subplots import make_subplots
import plotly.offline as pyo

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

def analyze_spending_by_category(df):
    """Analyze spending patterns by category"""
    
    # Filter for debit transactions (actual spending)
    spending_df = df[(df['Type'] == 'debit')].copy()
    
    # Add year-month column for time-based analysis
    spending_df['YearMonth'] = spending_df['Date'].dt.to_period('M')
    spending_df['Year'] = spending_df['Date'].dt.year
    spending_df['Month'] = spending_df['Date'].dt.month_name()
    
    # Category-wise spending analysis
    category_spending = spending_df.groupby('Category')['Amount'].agg(['sum', 'count', 'mean']).round(2)
    category_spending.columns = ['Total_Amount', 'Transaction_Count', 'Average_Amount']
    category_spending = category_spending.sort_values('Total_Amount', ascending=False)
    
    # Monthly category spending
    monthly_category = spending_df.groupby(['YearMonth', 'Category'])['Amount'].sum().unstack(fill_value=0)
    
    # For_Whom analysis
    for_whom_spending = spending_df.groupby('For_Whom')['Amount'].agg(['sum', 'count', 'mean']).round(2)
    for_whom_spending.columns = ['Total_Amount', 'Transaction_Count', 'Average_Amount']
    for_whom_spending = for_whom_spending.sort_values('Total_Amount', ascending=False)
    
    # Category + For_Whom breakdown for sunburst
    category_for_whom = spending_df.groupby(['Category', 'For_Whom'])['Amount'].sum().reset_index()
    
    return spending_df, category_spending, monthly_category, for_whom_spending, category_for_whom

def create_category_spending_charts(spending_df, category_spending, monthly_category):
    """Create traditional category spending charts using matplotlib"""
    
    fig, axes = plt.subplots(2, 2, figsize=(20, 16))
    fig.suptitle('Category-wise Spending Analysis', fontsize=16, y=0.98)
    
    # Chart 1: Total spending by category (Pie Chart)
    top_categories = category_spending.head(10)  # Top 10 categories
    colors = plt.cm.Set3(np.linspace(0, 1, len(top_categories)))
    
    wedges, texts, autotexts = axes[0,0].pie(top_categories['Total_Amount'], 
                                           labels=top_categories.index,
                                           autopct='%1.1f%%',
                                           colors=colors,
                                           startangle=90)
    axes[0,0].set_title('Total Spending by Category (Top 10)', fontsize=14, pad=20)
    
    # Make percentage text more readable
    for autotext in autotexts:
        autotext.set_color('black')
        autotext.set_weight('bold')
        autotext.set_fontsize(9)
    
    # Chart 2: Category spending bar chart with amounts
    top_8_categories = category_spending.head(8)
    bars = axes[0,1].bar(range(len(top_8_categories)), top_8_categories['Total_Amount'], 
                        color=colors[:len(top_8_categories)])
    axes[0,1].set_title('Top 8 Categories by Total Spending', fontsize=14, pad=20)
    axes[0,1].set_ylabel('Total Amount (₹)', fontsize=12)
    axes[0,1].set_xticks(range(len(top_8_categories)))
    axes[0,1].set_xticklabels(top_8_categories.index, rotation=45, ha='right')
    axes[0,1].grid(True, alpha=0.3)
    
    # Add value labels on bars
    for i, (bar, amount) in enumerate(zip(bars, top_8_categories['Total_Amount'])):
        axes[0,1].text(bar.get_x() + bar.get_width()/2, bar.get_height() + 1000,
                      f'₹{amount:,.0f}', ha='center', va='bottom', fontsize=10, weight='bold')
    
    # Chart 3: Monthly spending trend for top categories
    top_5_categories = category_spending.head(5).index
    monthly_top5 = monthly_category[top_5_categories]
    
    # Convert period index to datetime for plotting
    monthly_top5.index = monthly_top5.index.to_timestamp()
    
    for category in top_5_categories:
        axes[1,0].plot(monthly_top5.index, monthly_top5[category], 
                      marker='o', linewidth=2, label=category)
    
    axes[1,0].set_title('Monthly Spending Trend (Top 5 Categories)', fontsize=14, pad=20)
    axes[1,0].set_ylabel('Monthly Amount (₹)', fontsize=12)
    axes[1,0].tick_params(axis='x', rotation=45)
    axes[1,0].legend(bbox_to_anchor=(1.05, 1), loc='upper left')
    axes[1,0].grid(True, alpha=0.3)
    
    # Chart 4: Average transaction amount by category
    top_8_avg = category_spending.head(8)
    bars2 = axes[1,1].bar(range(len(top_8_avg)), top_8_avg['Average_Amount'], 
                         color=colors[:len(top_8_avg)], alpha=0.7)
    axes[1,1].set_title('Average Transaction Amount by Category', fontsize=14, pad=20)
    axes[1,1].set_ylabel('Average Amount (₹)', fontsize=12)
    axes[1,1].set_xticks(range(len(top_8_avg)))
    axes[1,1].set_xticklabels(top_8_avg.index, rotation=45, ha='right')
    axes[1,1].grid(True, alpha=0.3)
    
    # Add value labels on bars
    for i, (bar, amount) in enumerate(zip(bars2, top_8_avg['Average_Amount'])):
        axes[1,1].text(bar.get_x() + bar.get_width()/2, bar.get_height() + 50,
                      f'₹{amount:,.0f}', ha='center', va='bottom', fontsize=10, weight='bold')
    
    plt.tight_layout()
    plt.subplots_adjust(top=0.95)
    plt.savefig('category_spending_charts.png', dpi=300, bbox_inches='tight')
    plt.show()
    
    return fig

def create_sunburst_charts(category_for_whom, category_spending, for_whom_spending):
    """Create interactive sunburst charts using Plotly"""
    
    # Prepare data for sunburst chart
    # We'll create a hierarchical structure: Category -> For_Whom -> Amount
    
    # Create the sunburst data
    sunburst_data = []
    
    # Add root level (total)
    total_spending = category_for_whom['Amount'].sum()
    
    # Add category level data
    for category in category_spending.index:
        category_total = category_spending.loc[category, 'Total_Amount']
        category_pct = (category_total / total_spending) * 100
        
        # Add for_whom breakdown within each category
        category_data = category_for_whom[category_for_whom['Category'] == category]
        
        for _, row in category_data.iterrows():
            for_whom = row['For_Whom']
            amount = row['Amount']
            pct = (amount / total_spending) * 100
            
            sunburst_data.append({
                'ids': f"{category}-{for_whom}",
                'labels': f"{for_whom}\n₹{amount:,.0f}",
                'parents': category,
                'values': amount
            })
    
    # Add category totals
    for category in category_spending.index:
        category_total = category_spending.loc[category, 'Total_Amount']
        sunburst_data.append({
            'ids': category,
            'labels': f"{category}\n₹{category_total:,.0f}",
            'parents': "",
            'values': category_total
        })
    
    # Convert to DataFrame for easier handling
    sunburst_df = pd.DataFrame(sunburst_data)
    
    # Create the sunburst chart
    fig_sunburst = go.Figure(go.Sunburst(
        ids=sunburst_df['ids'],
        labels=sunburst_df['labels'],
        parents=sunburst_df['parents'],
        values=sunburst_df['values'],
        branchvalues="total",
        hovertemplate='<b>%{label}</b><br>Amount: ₹%{value:,.0f}<br>Percentage: %{percentParent}<extra></extra>',
        maxdepth=2,
    ))
    
    fig_sunburst.update_layout(
        title="Spending Breakdown: Category → For Whom",
        title_x=0.5,
        font_size=12,
        width=800,
        height=800
    )
    
    # Save as HTML file
    fig_sunburst.write_html("spending_sunburst_chart.html")
    
    # Create a second sunburst chart with different grouping (For_Whom -> Category)
    sunburst_data2 = []
    
    # Add for_whom level data first
    for for_whom in for_whom_spending.index:
        for_whom_total = for_whom_spending.loc[for_whom, 'Total_Amount']
        
        # Add category breakdown within each for_whom
        for_whom_data = category_for_whom[category_for_whom['For_Whom'] == for_whom]
        
        for _, row in for_whom_data.iterrows():
            category = row['Category']
            amount = row['Amount']
            
            sunburst_data2.append({
                'ids': f"{for_whom}-{category}",
                'labels': f"{category}\n₹{amount:,.0f}",
                'parents': for_whom,
                'values': amount
            })
    
    # Add for_whom totals
    for for_whom in for_whom_spending.index:
        for_whom_total = for_whom_spending.loc[for_whom, 'Total_Amount']
        sunburst_data2.append({
            'ids': for_whom,
            'labels': f"{for_whom}\n₹{for_whom_total:,.0f}",
            'parents': "",
            'values': for_whom_total
        })
    
    sunburst_df2 = pd.DataFrame(sunburst_data2)
    
    fig_sunburst2 = go.Figure(go.Sunburst(
        ids=sunburst_df2['ids'],
        labels=sunburst_df2['labels'],
        parents=sunburst_df2['parents'],
        values=sunburst_df2['values'],
        branchvalues="total",
        hovertemplate='<b>%{label}</b><br>Amount: ₹%{value:,.0f}<br>Percentage: %{percentParent}<extra></extra>',
        maxdepth=2,
    ))
    
    fig_sunburst2.update_layout(
        title="Spending Breakdown: For Whom → Category",
        title_x=0.5,
        font_size=12,
        width=800,
        height=800
    )
    
    fig_sunburst2.write_html("spending_sunburst_for_whom_chart.html")
    
    print("📊 Sunburst charts saved as:")
    print("   - spending_sunburst_chart.html (Category → For Whom)")
    print("   - spending_sunburst_for_whom_chart.html (For Whom → Category)")
    
    return fig_sunburst, fig_sunburst2

def print_category_analysis_summary(category_spending, for_whom_spending, spending_df):
    """Print detailed category analysis summary"""
    
    print("\n" + "="*70)
    print("CATEGORY-WISE SPENDING ANALYSIS")
    print("="*70)
    
    total_spending = spending_df['Amount'].sum()
    total_transactions = len(spending_df)
    
    print(f"\n📊 OVERALL SPENDING STATISTICS:")
    print(f"   Total Spending: ₹{total_spending:,.2f}")
    print(f"   Total Transactions: {total_transactions:,}")
    print(f"   Average Transaction: ₹{total_spending/total_transactions:,.2f}")
    print(f"   Analysis Period: {spending_df['Date'].min().strftime('%Y-%m-%d')} to {spending_df['Date'].max().strftime('%Y-%m-%d')}")
    
    print(f"\n💳 TOP SPENDING CATEGORIES:")
    for i, (category, data) in enumerate(category_spending.head(10).iterrows(), 1):
        percentage = (data['Total_Amount'] / total_spending) * 100
        print(f"   {i:2d}. {category:<20} ₹{data['Total_Amount']:>10,.0f} ({percentage:5.1f}%) | {int(data['Transaction_Count']):3d} transactions | Avg: ₹{data['Average_Amount']:,.0f}")
    
    print(f"\n👥 SPENDING BY BENEFICIARY (FOR_WHOM):")
    for i, (for_whom, data) in enumerate(for_whom_spending.head(8).iterrows(), 1):
        percentage = (data['Total_Amount'] / total_spending) * 100
        print(f"   {i:2d}. {for_whom:<15} ₹{data['Total_Amount']:>10,.0f} ({percentage:5.1f}%) | {int(data['Transaction_Count']):3d} transactions | Avg: ₹{data['Average_Amount']:,.0f}")
    
    # Monthly spending analysis
    monthly_spending = spending_df.groupby('YearMonth')['Amount'].sum()
    avg_monthly_spending = monthly_spending.mean()
    highest_month = monthly_spending.idxmax()
    lowest_month = monthly_spending.idxmin()
    
    print(f"\n📅 MONTHLY SPENDING PATTERNS:")
    print(f"   Average Monthly Spending: ₹{avg_monthly_spending:,.0f}")
    print(f"   Highest Spending Month: {highest_month} (₹{monthly_spending[highest_month]:,.0f})")
    print(f"   Lowest Spending Month: {lowest_month} (₹{monthly_spending[lowest_month]:,.0f})")
    
    # Category insights
    print(f"\n💡 KEY INSIGHTS:")
    
    # Find categories with high average transaction amounts
    high_avg_categories = category_spending[category_spending['Average_Amount'] > 5000]
    if not high_avg_categories.empty:
        print(f"   • High-value categories (avg >₹5k): {', '.join(high_avg_categories.index.tolist())}")
    
    # Find frequently used categories
    frequent_categories = category_spending[category_spending['Transaction_Count'] >= 10]
    if not frequent_categories.empty:
        print(f"   • Most frequent categories (≥10 transactions): {', '.join(frequent_categories.index.tolist())}")
    
    # Self vs Others spending
    self_spending = for_whom_spending.loc['Self', 'Total_Amount'] if 'Self' in for_whom_spending.index else 0
    others_spending = total_spending - self_spending
    self_percentage = (self_spending / total_spending) * 100
    
    print(f"   • Self spending: ₹{self_spending:,.0f} ({self_percentage:.1f}%)")
    print(f"   • Others spending: ₹{others_spending:,.0f} ({100-self_percentage:.1f}%)")
    
    # Top spending categories recommendation
    top_3_categories = category_spending.head(3)
    print(f"\n🎯 SPENDING OPTIMIZATION SUGGESTIONS:")
    print(f"   • Focus on optimizing these top 3 categories:")
    for category, data in top_3_categories.iterrows():
        percentage = (data['Total_Amount'] / total_spending) * 100
        print(f"     - {category}: ₹{data['Total_Amount']:,.0f} ({percentage:.1f}% of total spending)")
    
    print(f"   • Consider reviewing transactions above ₹{category_spending['Average_Amount'].quantile(0.8):,.0f} (80th percentile)")

def main():
    # File path
    file_path = r'labeled pw data.csv'
    
    print("Loading and processing transaction data...")
    df = load_and_process_data(file_path)
    
    print("\nAnalyzing spending patterns by category...")
    spending_df, category_spending, monthly_category, for_whom_spending, category_for_whom = analyze_spending_by_category(df)
    
    print(f"Analyzed {len(spending_df)} spending transactions")
    print(f"Found {len(category_spending)} unique categories")
    print(f"Found {len(for_whom_spending)} unique beneficiaries")
    
    print("\nCreating category spending charts...")
    create_category_spending_charts(spending_df, category_spending, monthly_category)
    
    print("\nCreating interactive sunburst charts...")
    create_sunburst_charts(category_for_whom, category_spending, for_whom_spending)
    
    print_category_analysis_summary(category_spending, for_whom_spending, spending_df)
    
    print(f"\n📈 Charts created:")
    print(f"   - category_spending_charts.png (Traditional charts)")
    print(f"   - spending_sunburst_chart.html (Interactive Category → For Whom)")
    print(f"   - spending_sunburst_for_whom_chart.html (Interactive For Whom → Category)")
    print("\nCategory analysis complete!")

if __name__ == "__main__":
    main()
