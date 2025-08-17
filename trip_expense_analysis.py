import pandas as pd
from datetime import datetime, timedelta

def load_and_analyze_trip_expenses(file_path):
    """Analyze trip expenses for February-March 2025 trip"""
    
    # Read the CSV file
    df = pd.read_csv(file_path)
    
    # Convert Date column to datetime
    df['Date'] = pd.to_datetime(df['Date'])
    
    # Filter out closed transactions (IS_CLOSED = TRUE)
    df_filtered = df[df['Is_Closed'] == False].copy()
    
    print(f"Total transactions: {len(df)}")
    print(f"After filtering closed transactions: {len(df_filtered)}")
    
    return df_filtered

def find_trip_transactions(df):
    """Find all transactions related to the February-March 2025 trip"""
    
    # Trip dates: 20th Feb to 2nd March 2025
    trip_start = datetime(2025, 2, 20)
    trip_end = datetime(2025, 3, 2)
    
    # Extended analysis period: 2 weeks before to 1 month after
    analysis_start = trip_start - timedelta(days=14)  # 6th Feb 2025
    analysis_end = trip_end + timedelta(days=30)      # 1st April 2025
    
    print(f"\n🗓️  TRIP ANALYSIS PERIOD:")
    print(f"   Trip Duration: {trip_start.strftime('%d %b %Y')} to {trip_end.strftime('%d %b %Y')}")
    print(f"   Analysis Period: {analysis_start.strftime('%d %b %Y')} to {analysis_end.strftime('%d %b %Y')}")
    print(f"   (Includes 2 weeks before for bookings and 1 month after for settlements)")
    
    # Filter transactions in the analysis period
    period_transactions = df[
        (df['Date'] >= analysis_start) & 
        (df['Date'] <= analysis_end)
    ].copy()
    
    # Find trip-related transactions
    # Primary filter: Category = Travel AND For_Whom = Friends
    trip_transactions = period_transactions[
        (period_transactions['Category'] == 'Travel') & 
        (period_transactions['For_Whom'] == 'Friends')
    ].copy()
    
    # DEBUG: Let's check what we're actually capturing
    print(f"\n🔍 DEBUG - WHAT WE'RE CAPTURING:")
    print(f"   Total transactions in analysis period: {len(period_transactions)}")
    print(f"   Travel + Friends transactions: {len(trip_transactions)}")
    
    # Show a preview of trip transactions by date
    if not trip_transactions.empty:
        print(f"\n   Preview of trip transactions:")
        for _, transaction in trip_transactions.head(10).iterrows():
            date_str = transaction['Date'].strftime('%d %b %Y')
            amount = transaction['Amount']
            trans_type = transaction['Type']
            description = transaction['Description'][:40]
            
            symbol = "➖" if trans_type == 'debit' else "➕"
            print(f"     {date_str} | {symbol} ₹{amount:>8,.0f} | {description}")
    
    # Also look for any travel transactions in the period (broader view)
    all_travel_transactions = period_transactions[
        period_transactions['Category'] == 'Travel'
    ].copy()
    
    # Look for potential trip-related transactions with keywords
    trip_keywords = ['trip', 'hotel', 'booking', 'flight', 'train', 'cab', 'taxi', 'uber', 'ola']
    potential_trip_transactions = period_transactions[
        period_transactions['Description'].str.contains('|'.join(trip_keywords), case=False, na=False)
    ].copy()
    
    return trip_transactions, all_travel_transactions, potential_trip_transactions, analysis_start, analysis_end

def calculate_net_expense(trip_transactions):
    """Calculate net expense from trip transactions"""
    
    # Separate debits (expenses) and credits (settlements/refunds)
    expenses = trip_transactions[trip_transactions['Type'] == 'debit']['Amount'].sum()
    settlements = trip_transactions[trip_transactions['Type'] == 'credit']['Amount'].sum()
    
    net_expense = expenses - settlements
    
    print(f"\n💰 NET EXPENSE CALCULATION:")
    print(f"   Total Expenses (Debits): ₹{expenses:,.2f}")
    print(f"   Total Settlements (Credits): ₹{settlements:,.2f}")
    print(f"   NET EXPENSE: ₹{net_expense:,.2f}")
    
    return expenses, settlements, net_expense

def print_detailed_transaction_analysis(trip_transactions, all_travel_transactions, potential_trip_transactions):
    """Print detailed analysis of all related transactions"""
    
    print(f"\n" + "="*80)
    print("DETAILED TRIP TRANSACTION ANALYSIS")
    print("="*80)
    
    print(f"\n📍 PRIMARY TRIP TRANSACTIONS (Category=Travel, For_Whom=Friends):")
    if not trip_transactions.empty:
        for _, transaction in trip_transactions.iterrows():
            date_str = transaction['Date'].strftime('%d %b %Y')
            amount = transaction['Amount']
            trans_type = transaction['Type']
            description = transaction['Description']
            account = transaction['Account']
            
            symbol = "➖" if trans_type == 'debit' else "➕"
            print(f"   {date_str} | {account} | {symbol} ₹{amount:>8,.0f} | {description[:60]}")
    else:
        print("   No transactions found with Category=Travel AND For_Whom=Friends")
    
    print(f"\n🧳 ALL TRAVEL TRANSACTIONS IN PERIOD:")
    if not all_travel_transactions.empty:
        for _, transaction in all_travel_transactions.iterrows():
            date_str = transaction['Date'].strftime('%d %b %Y')
            amount = transaction['Amount']
            trans_type = transaction['Type']
            description = transaction['Description']
            account = transaction['Account']
            for_whom = transaction['For_Whom']
            
            symbol = "➖" if trans_type == 'debit' else "➕"
            highlight = "🎯" if for_whom == 'Friends' else "  "
            print(f" {highlight} {date_str} | {account} | {symbol} ₹{amount:>8,.0f} | {for_whom:<10} | {description[:50]}")
    else:
        print("   No travel transactions found in the analysis period")
    
    print(f"\n🔍 POTENTIAL TRIP-RELATED TRANSACTIONS (Keywords: hotel, booking, flight, etc.):")
    if not potential_trip_transactions.empty:
        for _, transaction in potential_trip_transactions.iterrows():
            date_str = transaction['Date'].strftime('%d %b %Y')
            amount = transaction['Amount']
            trans_type = transaction['Type']
            description = transaction['Description']
            account = transaction['Account']
            category = transaction['Category']
            for_whom = transaction['For_Whom']
            
            symbol = "➖" if trans_type == 'debit' else "➕"
            print(f"   {date_str} | {account} | {symbol} ₹{amount:>8,.0f} | {category:<12} | {for_whom:<10} | {description[:40]}")
    else:
        print("   No potential trip-related transactions found with keywords")

def analyze_by_time_period(trip_transactions, analysis_start, analysis_end):
    """Analyze transactions by time periods with detailed breakdown"""
    
    trip_start = datetime(2025, 2, 20)
    trip_end = datetime(2025, 3, 2)
    
    # Categorize by time periods
    pre_trip = trip_transactions[trip_transactions['Date'] < trip_start]
    during_trip = trip_transactions[
        (trip_transactions['Date'] >= trip_start) & 
        (trip_transactions['Date'] <= trip_end)
    ]
    post_trip = trip_transactions[trip_transactions['Date'] > trip_end]
    
    print(f"\n📅 EXPENSE BREAKDOWN BY TIME PERIOD:")
    
    periods = [
        ("Pre-Trip (Bookings)", pre_trip),
        ("During Trip", during_trip), 
        ("Post-Trip (Settlements)", post_trip)
    ]
    
    for period_name, period_transactions in periods:
        if not period_transactions.empty:
            expenses = period_transactions[period_transactions['Type'] == 'debit']['Amount'].sum()
            settlements = period_transactions[period_transactions['Type'] == 'credit']['Amount'].sum()
            net = expenses - settlements
            count = len(period_transactions)
            
            print(f"\n   {period_name}:")
            print(f"     Transactions: {count}")
            print(f"     Expenses (Debits): ₹{expenses:,.0f}")
            print(f"     Settlements (Credits): ₹{settlements:,.0f}")
            print(f"     Net: ₹{net:,.0f}")
            
            # Show detailed transactions for debugging
            print(f"     DETAILED TRANSACTIONS:")
            for _, transaction in period_transactions.iterrows():
                date_str = transaction['Date'].strftime('%d %b %Y')
                amount = transaction['Amount']
                trans_type = transaction['Type']
                description = transaction['Description'][:50]
                account = transaction['Account']
                
                symbol = "➖" if trans_type == 'debit' else "➕"
                print(f"       {date_str} | {account} | {symbol} ₹{amount:>8,.0f} | {description}")
                
        else:
            print(f"\n   {period_name}: No transactions")

def main():
    # File path
    file_path = r'labeled pw data.csv'
    
    print("🧳 TRIP EXPENSE ANALYSIS: February-March 2025")
    print("="*60)
    
    print("Loading transaction data...")
    df = load_and_analyze_trip_expenses(file_path)
    
    print("Finding trip-related transactions...")
    trip_transactions, all_travel_transactions, potential_trip_transactions, analysis_start, analysis_end = find_trip_transactions(df)
    
    if not trip_transactions.empty:
        print(f"\n✅ Found {len(trip_transactions)} primary trip transactions")
        expenses, settlements, net_expense = calculate_net_expense(trip_transactions)
        
        print(f"\n🎯 EXPECTED vs ACTUAL:")
        expected_expense = 28000 + 5000  # 28k + 5k as mentioned
        print(f"   Expected: ₹{expected_expense:,}")
        print(f"   Actual: ₹{net_expense:,.0f}")
        difference = net_expense - expected_expense
        if difference > 0:
            print(f"   Difference: +₹{difference:,.0f} (over budget)")
        else:
            print(f"   Difference: ₹{difference:,.0f} (under budget)")
        
        analyze_by_time_period(trip_transactions, analysis_start, analysis_end)
    else:
        print(f"\n⚠️  No primary trip transactions found (Category=Travel, For_Whom=Friends)")
        print("   Let's check broader travel transactions...")
    
    print_detailed_transaction_analysis(trip_transactions, all_travel_transactions, potential_trip_transactions)
    
    # Summary
    print(f"\n" + "="*80)
    print("SUMMARY")
    print("="*80)
    
    if not trip_transactions.empty:
        print(f"✅ Primary trip transactions found: {len(trip_transactions)}")
        expenses, settlements, net_expense = calculate_net_expense(trip_transactions)
        print(f"🎯 Net expense for Feb-Mar 2025 trip: ₹{net_expense:,.0f}")
    else:
        print("❌ No primary trip transactions found with exact criteria")
        if not all_travel_transactions.empty:
            print(f"ℹ️  Found {len(all_travel_transactions)} travel transactions in the period")
            print("   Review the detailed list above to identify relevant transactions")
        if not potential_trip_transactions.empty:
            print(f"🔍 Found {len(potential_trip_transactions)} potential trip-related transactions")
            print("   Check the keyword-based matches above")

if __name__ == "__main__":
    main()
