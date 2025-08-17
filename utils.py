"""
Utility functions for transaction analysis
==========================================

Common operations and helpers for the transaction analyzer.
"""

import json
import pandas as pd
from datetime import datetime, timedelta
from typing import List, Dict, Any
from enhanced_analyzer import ConfigurableTransactionAnalyzer

class TransactionUtils:
    """Utility class for common transaction operations"""
    
    @staticmethod
    def find_transactions_by_keyword(analyzer, keyword: str) -> List[int]:
        """Find all transactions containing a keyword"""
        return [i for i, t in enumerate(analyzer.transactions) 
                if keyword.lower() in t.description.lower()]
    
    @staticmethod
    def find_transactions_by_amount_range(analyzer, min_amount: float, max_amount: float) -> List[int]:
        """Find transactions within amount range"""
        return [i for i, t in enumerate(analyzer.transactions) 
                if min_amount <= t.amount <= max_amount]
    
    @staticmethod
    def find_transactions_by_date_range(analyzer, start_date: str, end_date: str) -> List[int]:
        """Find transactions within date range (YYYY-MM-DD format)"""
        start = datetime.strptime(start_date, '%Y-%m-%d')
        end = datetime.strptime(end_date, '%Y-%m-%d')
        
        return [i for i, t in enumerate(analyzer.transactions) 
                if start <= datetime.strptime(t.date, '%Y-%m-%d') <= end]
    
    @staticmethod
    def get_monthly_summary(analyzer, year: int, month: int) -> Dict[str, Any]:
        """Get detailed summary for a specific month"""
        date_prefix = f"{year}-{month:02d}"
        month_transactions = [t for t in analyzer.transactions 
                            if t.date.startswith(date_prefix) and not t.is_closed and t.category != 'Transfer']
        
        debits = [t for t in month_transactions if t.transaction_type == 'debit']
        credits = [t for t in month_transactions if t.transaction_type == 'credit']
        
        total_spent = sum(t.amount for t in debits)
        total_received = sum(t.amount for t in credits)
        
        # Category breakdown
        category_spending = {}
        for t in debits:
            category = t.category or 'Unknown'
            category_spending[category] = category_spending.get(category, 0) + t.amount
        
        return {
            'month': f"{year}-{month:02d}",
            'total_spent': total_spent,
            'total_received': total_received,
            'net_flow': total_received - total_spent,
            'transaction_count': len(month_transactions),
            'category_breakdown': category_spending,
            'largest_expense': max(debits, key=lambda x: x.amount) if debits else None,
            'largest_income': max(credits, key=lambda x: x.amount) if credits else None
        }
    
    @staticmethod
    def export_to_csv(analyzer, filename: str = 'transactions.csv'):
        """Export transactions to CSV format"""
        data = []
        for t in analyzer.transactions:
            data.append({
                'Date': t.date,
                'Account': t.account,
                'Type': t.transaction_type,
                'Amount': t.amount,
                'Description': t.description,
                'Category': t.category or 'Unknown',
                'For_Whom': t.for_whom or 'Unknown',
                'Balance': t.balance,
                'Is_Closed': t.is_closed,
                'Group_ID': t.group_id or '',
                'UPI_Type': t.upi_extracted.get('type', '') if t.upi_extracted else '',
                'UPI_Recipient': (t.upi_extracted.get('recipient_name', '') or 
                                t.upi_extracted.get('merchant_name', '') or
                                t.upi_extracted.get('merchant_or_recipient', '')) if t.upi_extracted else ''
            })
        
        df = pd.DataFrame(data)
        df.to_csv(filename, index=False)
        print(f"Transactions exported to {filename}")
    
    @staticmethod
    def create_spending_budget(analyzer, monthly_budget: float) -> Dict[str, Any]:
        """Create a spending analysis against budget"""
        from collections import defaultdict
        
        monthly_spending = defaultdict(float)
        for t in analyzer.transactions:
            if t.transaction_type == 'debit' and not t.is_closed and t.category != 'Transfer':
                month_key = t.date[:7]  # YYYY-MM
                monthly_spending[month_key] += t.amount
        
        budget_analysis = {}
        for month, spent in monthly_spending.items():
            budget_analysis[month] = {
                'spent': spent,
                'budget': monthly_budget,
                'remaining': monthly_budget - spent,
                'percentage_used': (spent / monthly_budget) * 100,
                'status': 'Over Budget' if spent > monthly_budget else 'Within Budget'
            }
        
        return budget_analysis
    
    @staticmethod
    def find_recurring_transactions(analyzer, min_occurrences: int = 3) -> Dict[str, List]:
        """Find potentially recurring transactions based on similar amounts and descriptions"""
        from collections import defaultdict
        
        # Group by similar amounts (within 1% tolerance)
        amount_groups = defaultdict(list)
        
        for i, t in enumerate(analyzer.transactions):
            if t.transaction_type == 'debit' and not t.is_closed and t.category != 'Transfer':
                # Round amount to nearest 10 for grouping
                amount_key = round(t.amount / 10) * 10
                amount_groups[amount_key].append((i, t))
        
        recurring = {}
        for amount, transactions in amount_groups.items():
            if len(transactions) >= min_occurrences:
                # Group by similar descriptions
                desc_groups = defaultdict(list)
                for idx, t in transactions:
                    # Use first 20 characters for description grouping
                    desc_key = t.description[:20].upper()
                    desc_groups[desc_key].append((idx, t))
                
                for desc, desc_transactions in desc_groups.items():
                    if len(desc_transactions) >= min_occurrences:
                        recurring[f"{desc}_{amount}"] = [
                            {
                                'index': idx,
                                'date': t.date,
                                'amount': t.amount,
                                'description': t.description,
                                'category': t.category
                            } for idx, t in desc_transactions
                        ]
        
        return recurring

def quick_analysis():
    """Quick analysis with common operations"""
    print("Quick Transaction Analysis")
    print("=" * 30)
    
    # Load analyzer
    analyzer = ConfigurableTransactionAnalyzer()
    analyzer.load_data('Bank Accounts - Axis.tsv', 'Bank Accounts - RBL.tsv')
    analyzer.extract_upi_info()
    analyzer.detect_account_transfers()
    analyzer.find_closed_transactions()
    analyzer.auto_categorize_transactions()
    analyzer.smart_categorize_by_amount()
    
    utils = TransactionUtils()
    
    # Current month summary
    now = datetime.now()
    current_month = utils.get_monthly_summary(analyzer, now.year, now.month)
    
    print(f"\nCurrent Month ({current_month['month']}) Summary:")
    print(f"  Spent: ₹{current_month['total_spent']:,.2f}")
    print(f"  Received: ₹{current_month['total_received']:,.2f}")
    print(f"  Net Flow: ₹{current_month['net_flow']:,.2f}")
    print(f"  Transactions: {current_month['transaction_count']}")
    
    # Top spending categories this month
    if current_month['category_breakdown']:
        print(f"\n  Top Categories:")
        for category, amount in sorted(current_month['category_breakdown'].items(), 
                                     key=lambda x: x[1], reverse=True)[:3]:
            print(f"    {category}: ₹{amount:,.2f}")
    
    # Find high-value transactions (>5000)
    high_value = utils.find_transactions_by_amount_range(analyzer, 5000, float('inf'))
    print(f"\nHigh-value transactions (>₹5,000): {len(high_value)}")
    
    # Find food transactions
    food_transactions = utils.find_transactions_by_keyword(analyzer, 'food')
    total_food = sum(analyzer.transactions[i].amount for i in food_transactions 
                    if analyzer.transactions[i].transaction_type == 'debit')
    print(f"Food-related transactions: {len(food_transactions)} (₹{total_food:,.2f})")
    
    # Find recurring transactions
    recurring = utils.find_recurring_transactions(analyzer)
    print(f"Potentially recurring transactions: {len(recurring)} patterns")
    
    # Budget analysis (example with 50,000 monthly budget)
    budget_analysis = utils.create_spending_budget(analyzer, 50000)
    print(f"\nBudget Analysis (₹50,000/month):")
    for month, data in list(budget_analysis.items())[-3:]:  # Last 3 months
        status_emoji = "❌" if data['status'] == 'Over Budget' else "✅"
        print(f"  {month}: ₹{data['spent']:,.2f} ({data['percentage_used']:.1f}%) {status_emoji}")
    
    # Export data
    utils.export_to_csv(analyzer, 'quick_analysis_export.csv')
    
    return analyzer, utils

if __name__ == "__main__":
    analyzer, utils = quick_analysis()
