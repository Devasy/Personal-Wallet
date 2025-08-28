"""
Personal Finance Dashboard
=========================

A comprehensive Streamlit dashboard for tracking expenses, analyzing investments,
monitoring budgets, and visualizing financial data.

Inspired by existing analysis files:
- category_analysis.py: Advanced category breakdown and sunburst charts
- balance_analysis.py: Balance trends and account analysis
- investment_analysis.py: Investment tracking with targets
- trip_expense_analysis.py: Detailed expense tracking patterns
"""

import streamlit as st
import pandas as pd
import plotly.express as px
import plotly.graph_objects as go
from plotly.subplots import make_subplots
import numpy as np
from datetime import datetime, timedelta, date
import json
import os
import re

# Page configuration
st.set_page_config(
    page_title="Personal Finance Dashboard",
    page_icon="💰",
    layout="wide",
    initial_sidebar_state="expanded"
)

# CSS for better styling
st.markdown("""
<style>
    .metric-card {
        background: linear-gradient(90deg, #667eea 0%, #764ba2 100%);
        color: white;
        padding: 1rem;
        border-radius: 10px;
        margin: 0.5rem 0;
    }
    .positive-metric {
        background: linear-gradient(90deg, #4CAF50 0%, #45a049 100%);
    }
    .negative-metric {
        background: linear-gradient(90deg, #f44336 0%, #da190b 100%);
    }
    .sidebar .sidebar-content {
        background: linear-gradient(180deg, #f8f9fa 0%, #e9ecef 100%);
    }
</style>
""", unsafe_allow_html=True)

class FinanceDashboard:
    def __init__(self):
        self.data_file = "labeled pw data.csv"
        self.load_data()
        
    def load_data(self):
        """Load and process transaction data"""
        try:
            self.df = pd.read_csv(self.data_file)
            self.df['Date'] = pd.to_datetime(self.df['Date'])
            
            # Get unique values for dropdowns - more intelligently
            self.accounts = ['RBL', 'Axis']  # Fixed accounts as mentioned
            
            # Smart category suggestions based on existing data
            self.categories = [
                'Food', 'Bills', 'Personal', 'Transfer', 'Income', 'Investment', 
                'Travel', 'Vehicle/asset', 'Gift', 'Shopping', 'Healthcare', 
                'Entertainment', 'Education', 'Subscription'
            ]
            
            # Smart for_whom suggestions
            self.for_whom_options = [
                'Self', 'Family', 'Friends', 'Office colleauges', 'Parents',
                'Siblings', 'Unknown', 'Business'
            ]
            
            self.transaction_types = ['credit', 'debit']
            
            # Filter active transactions for analysis
            self.active_df = self.df[self.df['Is_Closed'] == False].copy()
            
            # Precompute some analysis data for better performance
            self.precompute_analysis_data()
            
        except FileNotFoundError:
            st.error(f"Data file '{self.data_file}' not found!")
            self.df = pd.DataFrame()
            self.active_df = pd.DataFrame()
            
    def precompute_analysis_data(self):
        """Precompute analysis data for better performance"""
        if not self.active_df.empty:
            # Category analysis like in category_analysis.py
            spending_df = self.active_df[self.active_df['Type'] == 'debit'].copy()
            self.category_spending = spending_df.groupby('Category')['Amount'].agg(['sum', 'count', 'mean']).round(2)
            self.category_spending.columns = ['Total_Amount', 'Transaction_Count', 'Average_Amount']
            self.category_spending = self.category_spending.sort_values('Total_Amount', ascending=False)
            
            # Investment analysis like in investment_analysis.py
            self.income_df = self.active_df[
                (self.active_df['Category'] == 'Income') & 
                (self.active_df['For_Whom'] == 'Self') & 
                (self.active_df['Type'] == 'credit')
            ].copy()
            
            self.investment_df = self.active_df[
                (self.active_df['Category'] == 'Investment') & 
                (self.active_df['For_Whom'] == 'Self')
            ].copy()
            
    def smart_categorize_transaction(self, description, amount, trans_type):
        """Smart categorization based on description patterns - inspired by existing analysis"""
        description_lower = description.lower()
        
        # UPI patterns
        if 'upi/' in description_lower:
            if any(word in description_lower for word in ['hotel', 'restaurant', 'zomato', 'swiggy', 'food']):
                return 'Food', 'Self' if amount < 500 else 'Friends'
            elif any(word in description_lower for word in ['uber', 'ola', 'cab', 'taxi']):
                return 'Travel', 'Self'
            elif any(word in description_lower for word in ['recharge', 'bill', 'electricity', 'gas']):
                return 'Bills', 'Self'
        
        # NEFT patterns for salary/income
        if 'neft' in description_lower and trans_type == 'credit':
            if any(word in description_lower for word in ['salary', 'pay', 'income', 'ltd', 'private', 'company']):
                return 'Income', 'Self'
            elif 'groww' in description_lower:
                return 'Investment', 'Self'
        
        # Investment patterns
        if any(word in description_lower for word in ['groww', 'zerodha', 'sip', 'mutual', 'nps', 'ach-dr']):
            return 'Investment', 'Self'
            
        # Default fallbacks
        if trans_type == 'credit':
            return 'Income', 'Self'
        else:
            if amount < 100:
                return 'Personal', 'Self'
            elif amount < 1000:
                return 'Food', 'Self'
            else:
                return 'Personal', 'Self'
                
    def get_last_balance(self, account):
        """Get the last known balance for an account"""
        account_data = self.df[self.df['Account'] == account].sort_values('Date')
        if not account_data.empty:
            return account_data.iloc[-1]['Balance']
        return 0.0
            
    def save_data(self):
        """Save updated data back to CSV"""
        try:
            self.df.to_csv(self.data_file, index=False)
            st.success("Data saved successfully!")
        except Exception as e:
            st.error(f"Error saving data: {str(e)}")
            
    def get_account_balance_trend(self, account, days=30):
        """Get balance trend for an account over specified days"""
        end_date = datetime.now()
        start_date = end_date - timedelta(days=days)
        
        account_data = self.active_df[
            (self.active_df['Account'] == account) & 
            (self.active_df['Date'] >= start_date)
        ].sort_values('Date')
        
        if account_data.empty:
            return pd.DataFrame()
            
        return account_data[['Date', 'Balance']].copy()
        
    def get_net_worth(self):
        """Calculate current net worth"""
        if self.active_df.empty:
            return 0
            
        latest_balances = {}
        for account in self.accounts:
            account_data = self.active_df[self.active_df['Account'] == account]
            if not account_data.empty:
                latest_balances[account] = account_data.iloc[-1]['Balance']
                
        return sum(latest_balances.values())
        
    def get_monthly_summary(self, year, month):
        """Get monthly summary for budget analysis"""
        month_data = self.active_df[
            (self.active_df['Date'].dt.year == year) & 
            (self.active_df['Date'].dt.month == month) &
            (self.active_df['Category'] != 'Transfer')  # Exclude transfers
        ]
        
        income = month_data[month_data['Type'] == 'credit']['Amount'].sum()
        expenses = month_data[month_data['Type'] == 'debit']['Amount'].sum()
        
        category_expenses = month_data[month_data['Type'] == 'debit'].groupby('Category')['Amount'].sum()
        
        return {
            'income': income,
            'expenses': expenses,
            'net': income - expenses,
            'category_breakdown': category_expenses.to_dict()
        }

# Initialize dashboard
@st.cache_data
def load_dashboard():
    return FinanceDashboard()

def main():
    # Sidebar navigation
    st.sidebar.title("📊 Finance Dashboard")
    page = st.sidebar.selectbox(
        "Choose a page:",
        ["🏠 Home", "💳 Transactions", "📈 Investment Analysis", "💰 Budget & Goals", "📊 Analytics & Filters"]
    )
    
    dashboard = load_dashboard()
    
    if page == "🏠 Home":
        show_home_page(dashboard)
    elif page == "💳 Transactions":
        show_transactions_page(dashboard)
    elif page == "📈 Investment Analysis":
        show_investment_page(dashboard)
    elif page == "💰 Budget & Goals":
        show_budget_page(dashboard)
    elif page == "📊 Analytics & Filters":
        show_analytics_page(dashboard)

def show_home_page(dashboard):
    """Display home page with overview metrics"""
    st.title("🏠 Personal Finance Overview")
    
    # Net Worth and Key Metrics
    col1, col2, col3, col4 = st.columns(4)
    
    net_worth = dashboard.get_net_worth()
    
    with col1:
        st.metric(
            label="💰 Net Worth",
            value=f"₹{net_worth:,.2f}",
            delta=None
        )
    
    # Get latest balances for each account
    rbl_data = dashboard.get_account_balance_trend('RBL', 30)
    axis_data = dashboard.get_account_balance_trend('Axis', 30)
    
    current_rbl = rbl_data.iloc[-1]['Balance'] if not rbl_data.empty else 0
    current_axis = axis_data.iloc[-1]['Balance'] if not axis_data.empty else 0
    
    with col2:
        st.metric(
            label="🏦 RBL Balance",
            value=f"₹{current_rbl:,.2f}",
            delta=None
        )
    
    with col3:
        st.metric(
            label="🏦 Axis Balance", 
            value=f"₹{current_axis:,.2f}",
            delta=None
        )
    
    # Monthly summary
    current_month = datetime.now().month
    current_year = datetime.now().year
    monthly_summary = dashboard.get_monthly_summary(current_year, current_month)
    
    with col4:
        st.metric(
            label="📅 This Month Net",
            value=f"₹{monthly_summary['net']:,.2f}",
            delta=f"Income: ₹{monthly_summary['income']:,.2f}"
        )
    
    # Balance trends
    st.subheader("📈 Account Balance Trends (Last 30 Days)")
    
    col1, col2 = st.columns(2)
    
    with col1:
        if not rbl_data.empty:
            fig_rbl = px.line(rbl_data, x='Date', y='Balance', 
                             title='RBL Account Balance',
                             color_discrete_sequence=['#1f77b4'])
            fig_rbl.update_layout(height=300)
            st.plotly_chart(fig_rbl, use_container_width=True)
        else:
            st.info("No RBL data available for the last 30 days")
    
    with col2:
        if not axis_data.empty:
            fig_axis = px.line(axis_data, x='Date', y='Balance',
                              title='Axis Account Balance',
                              color_discrete_sequence=['#ff7f0e'])
            fig_axis.update_layout(height=300)
            st.plotly_chart(fig_axis, use_container_width=True)
        else:
            st.info("No Axis data available for the last 30 days")
    
    # Recent transactions
    st.subheader("🔄 Recent Transactions")
    recent_transactions = dashboard.active_df.nlargest(10, 'Date')[
        ['Date', 'Account', 'Type', 'Amount', 'Description', 'Category', 'For_Whom']
    ]
    st.dataframe(recent_transactions, use_container_width=True)

def show_transactions_page(dashboard):
    """Display CRUD operations for transactions"""
    st.title("💳 Transaction Management")
    
    tab1, tab2, tab3, tab4 = st.tabs(["➕ Quick Add", "🤖 Smart Add", "📝 Edit/Delete", "📋 View All"])
    
    with tab1:
        st.subheader("Quick Transaction Entry")
        st.caption("For when you just made a payment or received money")
        
        # Quick entry form - user perspective
        col1, col2 = st.columns([2, 1])
        
        with col1:
            st.write("**What happened?**")
            quick_type = st.radio("", ["💰 I received money", "💸 I spent money"], horizontal=True)
            
            # Smart amount input
            amount = st.number_input("Amount (₹)", min_value=0.01, step=1.0, 
                                   help="Just the amount - no need for ₹ symbol")
            
            # Simple description
            if quick_type == "💸 I spent money":
                description = st.text_input("What did you spend on?", 
                                          placeholder="e.g., Lunch at Dominos, Uber to airport, Grocery shopping")
            else:
                description = st.text_input("What money did you receive?", 
                                          placeholder="e.g., Salary, Freelance payment, Money from friend")
            
        with col2:
            st.write("**Transaction Details**")
            account = st.selectbox("From which account?", dashboard.accounts, 
                                 help="Which bank account was used?")
            
            # Auto-suggest category and for_whom based on description
            if description:
                trans_type = 'credit' if quick_type == "💰 I received money" else 'debit'
                suggested_category, suggested_for_whom = dashboard.smart_categorize_transaction(
                    description, amount, trans_type)
                
                category = st.selectbox("Category", dashboard.categories, 
                                      index=dashboard.categories.index(suggested_category) if suggested_category in dashboard.categories else 0)
                for_whom = st.selectbox("For whom?", dashboard.for_whom_options,
                                      index=dashboard.for_whom_options.index(suggested_for_whom) if suggested_for_whom in dashboard.for_whom_options else 0)
            else:
                category = st.selectbox("Category", dashboard.categories)
                for_whom = st.selectbox("For whom?", dashboard.for_whom_options)
            
            # Auto-calculate new balance
            last_balance = dashboard.get_last_balance(account)
            if quick_type == "💰 I received money":
                new_balance = last_balance + amount
                st.success(f"New balance: ₹{new_balance:,.2f}")
            else:
                new_balance = last_balance - amount
                color = "green" if new_balance > 0 else "red"
                st.markdown(f"New balance: <span style='color: {color}'>₹{new_balance:,.2f}</span>", 
                           unsafe_allow_html=True)
        
        # Submit button
        if st.button("💾 Add Transaction", type="primary", use_container_width=True):
            if description and amount > 0:
                trans_type = 'credit' if quick_type == "💰 I received money" else 'debit'
                
                new_row = {
                    'Date': datetime.now().strftime('%Y-%m-%d'),
                    'Account': account,
                    'Type': trans_type,
                    'Amount': amount,
                    'Description': description,
                    'Category': category,
                    'For_Whom': for_whom,
                    'Balance': new_balance,
                    'Is_Closed': False,
                    'Group_ID': '',
                    'UPI_Type': 'P2M' if 'upi' in description.lower() else '',
                    'UPI_Recipient': ''
                }
                
                # Add to dataframe
                dashboard.df = pd.concat([dashboard.df, pd.DataFrame([new_row])], ignore_index=True)
                dashboard.save_data()
                st.success("✅ Transaction added successfully!")
                st.balloons()
                st.rerun()
            else:
                st.error("Please fill in the description and amount")
    
    with tab2:
        st.subheader("🤖 Smart Transaction Entry")
        st.caption("Paste UPI SMS or bank statement text for automatic parsing")
        
        # Smart SMS parsing
        sms_text = st.text_area("Paste your SMS or transaction text here:", 
                               placeholder="""Example: 
UPI/P2M/446332931241/ADITI SALES /xyz ch/Axis Bank Ltd. Rs.150 debited from account ending 1234
or
NEFT/CMS4071967948/SALARY CREDIT/ICICI BANK LIMITED Rs.53000 credited to account""",
                               height=100)
        
        if st.button("🔍 Parse Transaction"):
            if sms_text:
                # Simple SMS parsing logic
                amount_match = re.search(r'Rs\.?(\d+(?:,\d+)*(?:\.\d+)?)', sms_text)
                if amount_match:
                    amount = float(amount_match.group(1).replace(',', ''))
                    
                    # Determine transaction type
                    if 'credited' in sms_text.lower() or 'credit' in sms_text.lower():
                        trans_type = 'credit'
                        st.success(f"Found CREDIT transaction of ₹{amount:,.2f}")
                    elif 'debited' in sms_text.lower() or 'debit' in sms_text.lower():
                        trans_type = 'debit'
                        st.success(f"Found DEBIT transaction of ₹{amount:,.2f}")
                    else:
                        trans_type = 'debit'
                        st.warning(f"Found transaction of ₹{amount:,.2f} - assuming debit")
                    
                    # Auto-categorize
                    suggested_category, suggested_for_whom = dashboard.smart_categorize_transaction(
                        sms_text, amount, trans_type)
                    
                    # Show parsed data in form for confirmation
                    st.write("**Parsed Transaction - Please confirm:**")
                    
                    col1, col2 = st.columns(2)
                    with col1:
                        parsed_amount = st.number_input("Amount", value=amount)
                        parsed_desc = st.text_input("Description", value=sms_text[:100])
                        parsed_account = st.selectbox("Account", dashboard.accounts,
                                                    index=1 if 'axis' in sms_text.lower() else 0)
                        
                    with col2:
                        parsed_category = st.selectbox("Category", dashboard.categories,
                                                     index=dashboard.categories.index(suggested_category) if suggested_category in dashboard.categories else 0)
                        parsed_for_whom = st.selectbox("For Whom", dashboard.for_whom_options,
                                                     index=dashboard.for_whom_options.index(suggested_for_whom) if suggested_for_whom in dashboard.for_whom_options else 0)
                        parsed_type = st.selectbox("Type", ['credit', 'debit'], 
                                                 index=0 if trans_type == 'credit' else 1)
                    
                    # Calculate balance
                    last_balance = dashboard.get_last_balance(parsed_account)
                    new_balance = last_balance + parsed_amount if parsed_type == 'credit' else last_balance - parsed_amount
                    
                    if st.button("✅ Confirm & Add Transaction"):
                        new_row = {
                            'Date': datetime.now().strftime('%Y-%m-%d'),
                            'Account': parsed_account,
                            'Type': parsed_type,
                            'Amount': parsed_amount,
                            'Description': parsed_desc,
                            'Category': parsed_category,
                            'For_Whom': parsed_for_whom,
                            'Balance': new_balance,
                            'Is_Closed': False,
                            'Group_ID': '',
                            'UPI_Type': 'P2M' if 'upi' in parsed_desc.lower() else '',
                            'UPI_Recipient': ''
                        }
                        
                        dashboard.df = pd.concat([dashboard.df, pd.DataFrame([new_row])], ignore_index=True)
                        dashboard.save_data()
                        st.success("✅ Smart transaction added!")
                        st.rerun()
                else:
                    st.error("Could not parse amount from the text. Please use Quick Add instead.")
            else:
                st.warning("Please paste some transaction text to parse")
        
        # Show recent transactions for reference
        st.write("**Recent transactions for reference:**")
        recent = dashboard.df.nlargest(5, 'Date')[['Date', 'Description', 'Amount', 'Type', 'Category']]
        st.dataframe(recent, use_container_width=True)
    
    with tab3:
        st.subheader("📝 Edit or Delete Transactions")
        
        # Better search and filter
        col1, col2, col3, col4 = st.columns(4)
        with col1:
            search_account = st.selectbox("Account", ["All"] + dashboard.accounts)
        with col2:
            search_category = st.selectbox("Category", ["All"] + dashboard.categories)
        with col3:
            search_amount_range = st.selectbox("Amount Range", 
                                             ["All", "< ₹100", "₹100-1000", "₹1000-5000", "> ₹5000"])
        with col4:
            search_text = st.text_input("Search Description")
        
        # Apply filters
        filtered_df = dashboard.df.copy()
        if search_account != "All":
            filtered_df = filtered_df[filtered_df['Account'] == search_account]
        if search_category != "All":
            filtered_df = filtered_df[filtered_df['Category'] == search_category]
        if search_text:
            filtered_df = filtered_df[filtered_df['Description'].str.contains(search_text, case=False, na=False)]
        
        # Amount range filter
        if search_amount_range != "All":
            if search_amount_range == "< ₹100":
                filtered_df = filtered_df[filtered_df['Amount'] < 100]
            elif search_amount_range == "₹100-1000":
                filtered_df = filtered_df[(filtered_df['Amount'] >= 100) & (filtered_df['Amount'] <= 1000)]
            elif search_amount_range == "₹1000-5000":
                filtered_df = filtered_df[(filtered_df['Amount'] >= 1000) & (filtered_df['Amount'] <= 5000)]
            elif search_amount_range == "> ₹5000":
                filtered_df = filtered_df[filtered_df['Amount'] > 5000]
        
        st.write(f"Found {len(filtered_df)} transactions")
        
        # Display transactions with edit option
        if not filtered_df.empty:
            for idx, row in filtered_df.head(20).iterrows():
                with st.expander(f"📅 {row['Date']} | 💳 {row['Account']} | {'💰' if row['Type'] == 'credit' else '💸'} ₹{row['Amount']:,.0f} | {row['Description'][:60]}..."):
                    
                    col1, col2 = st.columns([4, 1])
                    
                    with col1:
                        # Quick edit form
                        with st.form(f"edit_form_{idx}"):
                            edit_col1, edit_col2, edit_col3 = st.columns(3)
                            
                            with edit_col1:
                                new_date = st.date_input("Date", value=pd.to_datetime(row['Date']).date(), key=f"date_{idx}")
                                new_amount = st.number_input("Amount", value=float(row['Amount']), key=f"amount_{idx}")
                            
                            with edit_col2:
                                new_account = st.selectbox("Account", dashboard.accounts, 
                                                         index=dashboard.accounts.index(row['Account']), key=f"account_{idx}")
                                new_type = st.selectbox("Type", dashboard.transaction_types,
                                                       index=dashboard.transaction_types.index(row['Type']), key=f"type_{idx}")
                            
                            with edit_col3:
                                new_category = st.selectbox("Category", dashboard.categories,
                                                          index=dashboard.categories.index(row['Category']), key=f"cat_{idx}")
                                new_for_whom = st.selectbox("For Whom", dashboard.for_whom_options,
                                                          index=dashboard.for_whom_options.index(row['For_Whom']), key=f"whom_{idx}")
                            
                            new_desc = st.text_input("Description", value=row['Description'], key=f"desc_{idx}")
                            new_balance = st.number_input("Balance", value=float(row['Balance']), key=f"balance_{idx}")
                            new_is_closed = st.checkbox("Is Closed", value=bool(row['Is_Closed']), key=f"closed_{idx}")
                            
                            col_update, col_duplicate = st.columns(2)
                            with col_update:
                                if st.form_submit_button("✏️ Update", key=f"update_{idx}"):
                                    # Update the row
                                    dashboard.df.loc[idx, 'Date'] = new_date.strftime('%Y-%m-%d')
                                    dashboard.df.loc[idx, 'Account'] = new_account
                                    dashboard.df.loc[idx, 'Type'] = new_type
                                    dashboard.df.loc[idx, 'Amount'] = new_amount
                                    dashboard.df.loc[idx, 'Description'] = new_desc
                                    dashboard.df.loc[idx, 'For_Whom'] = new_for_whom
                                    dashboard.df.loc[idx, 'Category'] = new_category
                                    dashboard.df.loc[idx, 'Is_Closed'] = new_is_closed
                                    dashboard.df.loc[idx, 'Balance'] = new_balance
                                    
                                    dashboard.save_data()
                                    st.success("✅ Transaction updated!")
                                    st.rerun()
                            
                            with col_duplicate:
                                if st.form_submit_button("📋 Duplicate", key=f"duplicate_{idx}"):
                                    # Create duplicate with today's date
                                    new_row = {
                                        'Date': datetime.now().strftime('%Y-%m-%d'),
                                        'Account': new_account,
                                        'Type': new_type,
                                        'Amount': new_amount,
                                        'Description': f"[COPY] {new_desc}",
                                        'Category': new_category,
                                        'For_Whom': new_for_whom,
                                        'Balance': new_balance,
                                        'Is_Closed': new_is_closed,
                                        'Group_ID': '',
                                        'UPI_Type': '',
                                        'UPI_Recipient': ''
                                    }
                                    
                                    dashboard.df = pd.concat([dashboard.df, pd.DataFrame([new_row])], ignore_index=True)
                                    dashboard.save_data()
                                    st.success("✅ Transaction duplicated!")
                                    st.rerun()
                    
                    with col2:
                        st.write("")  # Spacing
                        st.write("")  # Spacing
                        if st.button("🗑️ Delete", key=f"delete_{idx}", type="secondary"):
                            if st.button("⚠️ Confirm Delete", key=f"confirm_delete_{idx}"):
                                dashboard.df = dashboard.df.drop(idx).reset_index(drop=True)
                                dashboard.save_data()
                                st.success("✅ Transaction deleted!")
                                st.rerun()
        else:
            st.info("No transactions found matching your criteria.")
    
    with tab4:
        st.subheader("📋 All Transactions")
        
        # Enhanced display options
        col1, col2, col3, col4 = st.columns(4)
        with col1:
            show_closed = st.checkbox("Include Closed Transactions", value=False)
        with col2:
            rows_to_show = st.selectbox("Rows to display", [25, 50, 100, 200, 500])
        with col3:
            sort_by = st.selectbox("Sort by", ['Date', 'Amount', 'Account', 'Category'])
        with col4:
            sort_order = st.selectbox("Order", ['Newest First', 'Oldest First', 'Highest Amount', 'Lowest Amount'])
        
        # Prepare data to display
        display_df = dashboard.df.copy() if show_closed else dashboard.active_df.copy()
        
        # Apply sorting
        if sort_by == 'Date':
            ascending = sort_order == 'Oldest First'
        elif sort_by == 'Amount':
            ascending = sort_order == 'Lowest Amount'
        else:
            ascending = True
            
        display_df = display_df.sort_values(sort_by, ascending=ascending).head(rows_to_show)
        
        # Enhanced dataframe display with better formatting
        styled_df = display_df[['Date', 'Account', 'Type', 'Amount', 'Description', 'Category', 'For_Whom', 'Balance', 'Is_Closed']].copy()
        
        # Format amounts
        styled_df['Amount'] = styled_df['Amount'].apply(lambda x: f"₹{x:,.2f}")
        styled_df['Balance'] = styled_df['Balance'].apply(lambda x: f"₹{x:,.2f}")
        
        st.dataframe(styled_df, use_container_width=True, height=400)
        
        # Enhanced summary stats with insights from existing analysis
        st.subheader("📊 Transaction Summary")
        col1, col2, col3, col4 = st.columns(4)
        
        with col1:
            st.metric("Total Transactions", len(display_df))
        with col2:
            total_credits = display_df[display_df['Type'] == 'credit']['Amount'].sum()
            st.metric("Total Credits", f"₹{total_credits:,.2f}")
        with col3:
            total_debits = display_df[display_df['Type'] == 'debit']['Amount'].sum()
            st.metric("Total Debits", f"₹{total_debits:,.2f}")
        with col4:
            st.metric("Net Amount", f"₹{total_credits - total_debits:,.2f}")
        
        # Category breakdown insights
        if not display_df.empty:
            st.subheader("🎯 Quick Insights")
            col1, col2 = st.columns(2)
            
            with col1:
                # Top spending categories
                spending_data = display_df[display_df['Type'] == 'debit']
                if not spending_data.empty:
                    top_categories = spending_data.groupby('Category')['Amount'].sum().nlargest(5)
                    st.write("**Top 5 Spending Categories:**")
                    for cat, amount in top_categories.items():
                        st.write(f"• {cat}: ₹{amount:,.0f}")
            
            with col2:
                # Spending by beneficiary
                spending_for_whom = spending_data.groupby('For_Whom')['Amount'].sum().nlargest(5) if not spending_data.empty else pd.Series()
                if not spending_for_whom.empty:
                    st.write("**Top 5 Spending Beneficiaries:**")
                    for whom, amount in spending_for_whom.items():
                        st.write(f"• {whom}: ₹{amount:,.0f}")

def show_investment_page(dashboard):
    """Display investment analysis - inspired by investment_analysis.py"""
    st.title("📈 Investment Analysis")
    
    # Enhanced investment analysis based on investment_analysis.py patterns
    if hasattr(dashboard, 'investment_df') and hasattr(dashboard, 'income_df'):
        investment_df = dashboard.investment_df
        income_df = dashboard.income_df
    else:
        # Fallback if precompute didn't work
        investment_df = dashboard.active_df[
            (dashboard.active_df['Category'] == 'Investment') & 
            (dashboard.active_df['For_Whom'] == 'Self')
        ].copy()
        income_df = dashboard.active_df[
            (dashboard.active_df['Category'] == 'Income') & 
            (dashboard.active_df['For_Whom'] == 'Self') & 
            (dashboard.active_df['Type'] == 'credit')
        ].copy()
    
    # Also include Groww transactions as investments (like in the original analysis)
    groww_transactions = dashboard.active_df[
        dashboard.active_df['Description'].str.contains('Groww|ICCL-Groww', case=False, na=False)
    ].copy()
    
    # Combine investment data
    all_investment_data = pd.concat([investment_df, groww_transactions]).drop_duplicates()
    
    if all_investment_data.empty and income_df.empty:
        st.warning("No investment or income data found. Investment tracking requires transactions with 'Income' or 'Investment' categories, or Groww-related transactions.")
        return
    
    tab1, tab2, tab3, tab4 = st.tabs(["📊 Monthly Analysis", "📈 Performance Tracking", "💼 Portfolio Breakdown", "🎯 Goals & Targets"])
    
    with tab1:
        st.subheader("Monthly Investment vs Income Analysis")
        st.caption("Based on your investment_analysis.py - tracking 30% and 40% investment targets")
        
        # Extract monthly data like in investment_analysis.py
        if not income_df.empty:
            income_df['YearMonth'] = income_df['Date'].dt.to_period('M')
            monthly_income = income_df.groupby('YearMonth')['Amount'].sum().reset_index()
            monthly_income.columns = ['YearMonth', 'Income']
        else:
            monthly_income = pd.DataFrame(columns=['YearMonth', 'Income'])
        
        if not all_investment_data.empty:
            investment_debits = all_investment_data[all_investment_data['Type'] == 'debit'].copy()
            investment_debits['YearMonth'] = investment_debits['Date'].dt.to_period('M')
            monthly_investments = investment_debits.groupby('YearMonth')['Amount'].sum().reset_index()
            monthly_investments.columns = ['YearMonth', 'Actual_Investment']
        else:
            monthly_investments = pd.DataFrame(columns=['YearMonth', 'Actual_Investment'])
        
        # Merge and calculate targets
        if not monthly_income.empty and not monthly_investments.empty:
            monthly_data = pd.merge(monthly_income, monthly_investments, on='YearMonth', how='outer')
            monthly_data['Income'] = monthly_data['Income'].fillna(0)
            monthly_data['Actual_Investment'] = monthly_data['Actual_Investment'].fillna(0)
            
            # Calculate targets (30% and 40% like in original analysis)
            monthly_data['Expected_Investment_30%'] = monthly_data['Income'] * 0.30
            monthly_data['Expected_Investment_40%'] = monthly_data['Income'] * 0.40
            monthly_data['Investment_Percentage'] = np.where(
                monthly_data['Income'] > 0,
                (monthly_data['Actual_Investment'] / monthly_data['Income']) * 100,
                0
            )
            
            # Convert to datetime for plotting
            monthly_data['Date'] = monthly_data['YearMonth'].dt.to_timestamp()
            
            # Create stepped chart like in investment_analysis.py
            fig = make_subplots(
                rows=3, cols=1,
                subplot_titles=('Monthly Investment: Expected vs Actual', 
                              'Cumulative Investment Performance', 
                              'Investment Percentage vs Target'),
                vertical_spacing=0.08
            )
            
            # Chart 1: Monthly investments with step lines
            fig.add_trace(go.Bar(
                x=monthly_data['Date'], y=monthly_data['Expected_Investment_30%'], 
                name='Expected 30%', marker_color='lightcoral', opacity=0.7
            ), row=1, col=1)
            
            fig.add_trace(go.Bar(
                x=monthly_data['Date'], y=monthly_data['Expected_Investment_40%'], 
                name='Expected 40%', marker_color='lightblue', opacity=0.7
            ), row=1, col=1)
            
            fig.add_trace(go.Bar(
                x=monthly_data['Date'], y=monthly_data['Actual_Investment'], 
                name='Actual Investment', marker_color='forestgreen', opacity=0.8
            ), row=1, col=1)
            
            # Chart 2: Cumulative
            cumulative_actual = monthly_data['Actual_Investment'].cumsum()
            cumulative_30 = monthly_data['Expected_Investment_30%'].cumsum()
            cumulative_40 = monthly_data['Expected_Investment_40%'].cumsum()
            
            fig.add_trace(go.Scatter(
                x=monthly_data['Date'], y=cumulative_actual, 
                mode='lines+markers', name='Cumulative Actual', line=dict(color='darkgreen', width=3)
            ), row=2, col=1)
            
            fig.add_trace(go.Scatter(
                x=monthly_data['Date'], y=cumulative_30, 
                mode='lines', name='Cumulative 30% Target', line=dict(color='orange', dash='dash')
            ), row=2, col=1)
            
            fig.add_trace(go.Scatter(
                x=monthly_data['Date'], y=cumulative_40, 
                mode='lines', name='Cumulative 40% Target', line=dict(color='red', dash='dash')
            ), row=2, col=1)
            
            # Chart 3: Investment percentage
            fig.add_trace(go.Scatter(
                x=monthly_data['Date'], y=monthly_data['Investment_Percentage'], 
                mode='lines+markers', name='Actual %', line=dict(color='darkgreen', width=3),
                hovertemplate='Date: %{x}<br>Investment %: %{y:.1f}%<extra></extra>'
            ), row=3, col=1)
            
            fig.add_hline(y=30, line_dash="dash", line_color="orange", 
                         annotation_text="30% Target", row=3, col=1)
            fig.add_hline(y=40, line_dash="dash", line_color="red", 
                         annotation_text="40% Target", row=3, col=1)
            
            fig.update_layout(height=800, showlegend=True, 
                            title_text="Investment Analysis Dashboard")
            
            st.plotly_chart(fig, use_container_width=True)
            
            # Summary statistics like in original analysis
            col1, col2, col3, col4 = st.columns(4)
            
            total_income = monthly_data['Income'].sum()
            total_investment = monthly_data['Actual_Investment'].sum()
            overall_investment_pct = (total_investment / total_income * 100) if total_income > 0 else 0
            
            with col1:
                st.metric("Total Income", f"₹{total_income:,.0f}")
            with col2:
                st.metric("Total Investment", f"₹{total_investment:,.0f}")
            with col3:
                st.metric("Investment Rate", f"{overall_investment_pct:.1f}%")
            with col4:
                target_status = "🟢 Excellent!" if overall_investment_pct >= 40 else "🟡 Good" if overall_investment_pct >= 30 else "🔴 Below Target"
                st.metric("Target Status", target_status)
                
        else:
            st.info("Need both income and investment data for monthly analysis")
    
    with tab2:
        st.subheader("Investment Performance Tracking")
        
        if not all_investment_data.empty:
            # Performance over time
            investment_sorted = all_investment_data.sort_values('Date')
            
            # Separate credits (returns) and debits (investments)
            investment_outflow = investment_sorted[investment_sorted['Type'] == 'debit']['Amount'].cumsum()
            investment_returns = investment_sorted[investment_sorted['Type'] == 'credit']['Amount'].cumsum()
            
            fig = go.Figure()
            
            if not investment_outflow.empty:
                fig.add_trace(go.Scatter(
                    x=investment_sorted[investment_sorted['Type'] == 'debit']['Date'],
                    y=investment_outflow,
                    mode='lines+markers',
                    name='Cumulative Investment',
                    line=dict(color='red', width=2)
                ))
            
            if not investment_returns.empty:
                fig.add_trace(go.Scatter(
                    x=investment_sorted[investment_sorted['Type'] == 'credit']['Date'],
                    y=investment_returns,
                    mode='lines+markers',
                    name='Cumulative Returns',
                    line=dict(color='green', width=2)
                ))
            
            fig.update_layout(
                title='Cumulative Investment vs Returns',
                xaxis_title='Date',
                yaxis_title='Amount (₹)',
                hovermode='x'
            )
            
            st.plotly_chart(fig, use_container_width=True)
            
            # Investment breakdown by source (like in original analysis)
            st.subheader("Investment Breakdown by Source")
            
            investment_patterns = {
                'Mutual Funds/Groww': all_investment_data[all_investment_data['Description'].str.contains('Groww|ICCL-Groww', case=False, na=False)],
                'NPS': all_investment_data[all_investment_data['Description'].str.contains('NPS', case=False, na=False)],
                'SIP/ACH': all_investment_data[all_investment_data['Description'].str.contains('Indian Clearing Corp|ACH-DR', case=False, na=False)],
                'Direct Investment': all_investment_data[all_investment_data['Category'] == 'Investment']
            }
            
            breakdown_data = []
            for category, transactions in investment_patterns.items():
                if not transactions.empty:
                    debits = transactions[transactions['Type'] == 'debit']['Amount'].sum()
                    credits = transactions[transactions['Type'] == 'credit']['Amount'].sum()
                    net = debits - credits
                    count = len(transactions)
                    
                    breakdown_data.append({
                        'Category': category,
                        'Investment (Out)': debits,
                        'Returns (In)': credits,
                        'Net Investment': net,
                        'Transactions': count
                    })
            
            if breakdown_data:
                breakdown_df = pd.DataFrame(breakdown_data)
                st.dataframe(breakdown_df, use_container_width=True)
                
                # Pie chart of investment distribution
                investment_pie = breakdown_df[breakdown_df['Net Investment'] > 0]
                if not investment_pie.empty:
                    fig_pie = px.pie(investment_pie, values='Net Investment', names='Category',
                                   title='Investment Distribution by Category')
                    st.plotly_chart(fig_pie, use_container_width=True)
        else:
            st.info("No investment transactions found for performance tracking")
    
    with tab3:
        st.subheader("Portfolio Breakdown")
        
        if not all_investment_data.empty:
            # Recent investment transactions
            st.write("**Recent Investment Transactions**")
            recent_investments = all_investment_data.nlargest(15, 'Date')[
                ['Date', 'Account', 'Type', 'Amount', 'Description', 'Balance']
            ]
            st.dataframe(recent_investments, use_container_width=True)
            
            # Investment summary by description patterns
            st.write("**Investment Summary by Platform**")
            
            # Group similar descriptions
            investment_summary = all_investment_data.groupby('Description')['Amount'].agg(['sum', 'count']).reset_index()
            investment_summary.columns = ['Description', 'Total_Amount', 'Count']
            investment_summary = investment_summary.sort_values('Total_Amount', ascending=False).head(10)
            
            st.dataframe(investment_summary, use_container_width=True)
        else:
            st.info("No investment portfolio data available")
    
    with tab4:
        st.subheader("Investment Goals & Target Tracking")
        
        # Based on investment_analysis.py recommendations
        avg_salary = 53000  # From your analysis files
        
        col1, col2 = st.columns(2)
        
        with col1:
            st.write("**Monthly Investment Targets**")
            target_30_monthly = avg_salary * 0.30
            target_40_monthly = avg_salary * 0.40
            
            st.metric("30% Target", f"₹{target_30_monthly:,.0f}/month")
            st.metric("40% Target", f"₹{target_40_monthly:,.0f}/month")
            
            # Current month performance
            current_month = datetime.now().month
            current_year = datetime.now().year
            
            current_month_investment = 0
            current_month_income = 0
            
            if not all_investment_data.empty:
                current_investments = all_investment_data[
                    (all_investment_data['Date'].dt.year == current_year) &
                    (all_investment_data['Date'].dt.month == current_month) &
                    (all_investment_data['Type'] == 'debit')
                ]
                current_month_investment = current_investments['Amount'].sum()
            
            if not income_df.empty:
                current_income = income_df[
                    (income_df['Date'].dt.year == current_year) &
                    (income_df['Date'].dt.month == current_month)
                ]
                current_month_income = current_income['Amount'].sum()
            
            # Progress bars
            if current_month_income > 0:
                progress_30 = min(100, (current_month_investment / target_30_monthly) * 100)
                progress_40 = min(100, (current_month_investment / target_40_monthly) * 100)
                
                st.write("**This Month's Progress**")
                st.progress(progress_30 / 100)
                st.write(f"30% Target: {progress_30:.1f}% (₹{current_month_investment:,.0f} / ₹{target_30_monthly:,.0f})")
                
                st.progress(progress_40 / 100)
                st.write(f"40% Target: {progress_40:.1f}% (₹{current_month_investment:,.0f} / ₹{target_40_monthly:,.0f})")
            else:
                st.info("No income data for current month to calculate progress")
        
        with col2:
            st.write("**Investment Recommendations**")
            
            # Smart recommendations based on current performance
            if 'monthly_data' in locals() and not monthly_data.empty:
                recent_avg_investment = monthly_data['Actual_Investment'].tail(3).mean()
                recent_avg_income = monthly_data['Income'].tail(3).mean()
                
                if recent_avg_income > 0:
                    current_rate = (recent_avg_investment / recent_avg_income) * 100
                    
                    if current_rate < 30:
                        shortfall = target_30_monthly - recent_avg_investment
                        st.warning(f"📈 **Action Needed**: Increase monthly investment by ₹{shortfall:,.0f} to reach 30% target")
                        st.write("**Suggestions:**")
                        st.write("• Set up automatic SIP for ₹5,000-10,000")
                        st.write("• Review and cut unnecessary expenses")
                        st.write("• Consider systematic investment plans")
                    elif current_rate < 40:
                        st.success("✅ **Good Progress**: Meeting 30% target!")
                        shortfall_40 = target_40_monthly - recent_avg_investment
                        st.info(f"💡 **Next Goal**: Add ₹{shortfall_40:,.0f}/month to reach 40% target")
                        st.write("**Advanced Strategies:**")
                        st.write("• Diversify into debt funds")
                        st.write("• Explore tax-saving investments")
                        st.write("• Consider increasing equity allocation")
                    else:
                        st.success("🎉 **Excellent**: Exceeding 40% target!")
                        st.write("**Optimization Tips:**")
                        st.write("• Review asset allocation")
                        st.write("• Consider rebalancing portfolio")
                        st.write("• Explore advanced investment options")
            
            # Investment tips based on existing analysis patterns
            st.write("**Investment Tips:**")
            st.write("• Track investment returns separately from principal")
            st.write("• Use category 'Investment' for all investment transactions")
            st.write("• Set 'For_Whom' as 'Self' for personal investments")
            st.write("• Monitor Groww and other platform transactions")

def show_budget_page(dashboard):
    """Display budget analysis and goals tracking"""
    st.title("💰 Budget Analysis & Goals Tracking")
    
    tab1, tab2, tab3 = st.tabs(["📊 Monthly Budget", "🎯 Goals Tracking", "📈 Spending Trends"])
    
    with tab1:
        st.subheader("Monthly Budget Analysis")
        
        # Month selection
        col1, col2 = st.columns(2)
        with col1:
            selected_year = st.selectbox("Year", range(2020, 2030), index=range(2020, 2030).index(datetime.now().year))
        with col2:
            selected_month = st.selectbox("Month", range(1, 13), index=datetime.now().month - 1)
        
        monthly_summary = dashboard.get_monthly_summary(selected_year, selected_month)
        
        # Display metrics
        col1, col2, col3, col4 = st.columns(4)
        with col1:
            st.metric("Monthly Income", f"₹{monthly_summary['income']:,.2f}")
        with col2:
            st.metric("Monthly Expenses", f"₹{monthly_summary['expenses']:,.2f}")
        with col3:
            savings_rate = ((monthly_summary['income'] - monthly_summary['expenses']) / monthly_summary['income'] * 100) if monthly_summary['income'] > 0 else 0
            st.metric("Savings Rate", f"{savings_rate:.1f}%")
        with col4:
            st.metric("Net Amount", f"₹{monthly_summary['net']:,.2f}")
        
        # Category breakdown
        if monthly_summary['category_breakdown']:
            category_df = pd.DataFrame(list(monthly_summary['category_breakdown'].items()), 
                                     columns=['Category', 'Amount'])
            category_df = category_df.sort_values('Amount', ascending=False)
            
            col1, col2 = st.columns(2)
            
            with col1:
                fig = px.pie(category_df, values='Amount', names='Category',
                           title='Expense Breakdown by Category')
                st.plotly_chart(fig, use_container_width=True)
            
            with col2:
                fig = px.bar(category_df, x='Category', y='Amount',
                           title='Category-wise Expenses')
                fig.update_xaxis(tickangle=45)
                st.plotly_chart(fig, use_container_width=True)
    
    with tab2:
        st.subheader("Financial Goals Tracking")
        
        # Simple goals tracking (you can expand this)
        st.info("💡 Future Enhancement: Add goal setting and tracking functionality")
        
        # For now, show some basic goal suggestions based on data
        current_monthly = dashboard.get_monthly_summary(datetime.now().year, datetime.now().month)
        
        st.write("### Suggested Financial Goals Based on Your Data:")
        
        col1, col2 = st.columns(2)
        
        with col1:
            st.write("**Emergency Fund Goal**")
            emergency_fund_target = current_monthly['expenses'] * 6
            current_savings = dashboard.get_net_worth()
            emergency_fund_progress = min(100, (current_savings / emergency_fund_target) * 100) if emergency_fund_target > 0 else 0
            
            st.progress(emergency_fund_progress / 100)
            st.write(f"Target: ₹{emergency_fund_target:,.2f}")
            st.write(f"Current: ₹{current_savings:,.2f}")
            st.write(f"Progress: {emergency_fund_progress:.1f}%")
        
        with col2:
            st.write("**Monthly Savings Goal (20% of Income)**")
            savings_target = current_monthly['income'] * 0.2
            actual_savings = current_monthly['net']
            savings_progress = min(100, (actual_savings / savings_target) * 100) if savings_target > 0 else 0
            
            st.progress(savings_progress / 100)
            st.write(f"Target: ₹{savings_target:,.2f}")
            st.write(f"Actual: ₹{actual_savings:,.2f}")
            st.write(f"Achievement: {savings_progress:.1f}%")
    
    with tab3:
        st.subheader("Spending Trends Analysis")
        
        # Monthly spending trends
        monthly_data = dashboard.active_df[dashboard.active_df['Category'] != 'Transfer'].copy()
        monthly_data['Year_Month'] = monthly_data['Date'].dt.to_period('M')
        
        monthly_spending = monthly_data[monthly_data['Type'] == 'debit'].groupby('Year_Month')['Amount'].sum().reset_index()
        monthly_spending['Year_Month'] = monthly_spending['Year_Month'].astype(str)
        
        fig = px.line(monthly_spending, x='Year_Month', y='Amount',
                     title='Monthly Spending Trend',
                     markers=True)
        st.plotly_chart(fig, use_container_width=True)
        
        # Category-wise trends
        category_monthly = monthly_data[monthly_data['Type'] == 'debit'].groupby(['Year_Month', 'Category'])['Amount'].sum().reset_index()
        category_monthly['Year_Month'] = category_monthly['Year_Month'].astype(str)
        
        fig = px.line(category_monthly, x='Year_Month', y='Amount', color='Category',
                     title='Category-wise Spending Trends')
        st.plotly_chart(fig, use_container_width=True)

def show_analytics_page(dashboard):
    """Display advanced analytics and filters - inspired by category_analysis.py and balance_analysis.py"""
    st.title("📊 Advanced Analytics & Filters")
    
    tab1, tab2, tab3, tab4 = st.tabs(["🔍 Smart Filters", "📈 Category Analysis", "💰 Balance Analysis", "🧳 Trip Analysis"])
    
    with tab1:
        st.subheader("Advanced Filtering & Search")
        
        col1, col2, col3 = st.columns(3)
        
        with col1:
            # Date range filter
            st.write("**Date Range**")
            start_date = st.date_input("Start Date", value=datetime.now().date() - timedelta(days=90))
            end_date = st.date_input("End Date", value=datetime.now().date())
            
        with col2:
            # Amount range filter
            st.write("**Amount Range**")
            min_amount = st.number_input("Minimum Amount", value=0.0)
            max_amount = st.number_input("Maximum Amount", value=100000.0)
            
        with col3:
            # Multiple selection filters
            st.write("**Categories**")
            selected_categories = st.multiselect("Select Categories", dashboard.categories, default=dashboard.categories)
            
            st.write("**Accounts**")
            selected_accounts = st.multiselect("Select Accounts", dashboard.accounts, default=dashboard.accounts)
        
        # Apply filters
        filtered_data = dashboard.active_df[
            (dashboard.active_df['Date'] >= pd.to_datetime(start_date)) &
            (dashboard.active_df['Date'] <= pd.to_datetime(end_date)) &
            (dashboard.active_df['Amount'] >= min_amount) &
            (dashboard.active_df['Amount'] <= max_amount) &
            (dashboard.active_df['Category'].isin(selected_categories)) &
            (dashboard.active_df['Account'].isin(selected_accounts))
        ]
        
        st.write(f"**Filtered Results: {len(filtered_data)} transactions**")
        
        if not filtered_data.empty:
            # Summary of filtered data with enhanced insights
            col1, col2, col3, col4 = st.columns(4)
            
            total_credits = filtered_data[filtered_data['Type'] == 'credit']['Amount'].sum()
            total_debits = filtered_data[filtered_data['Type'] == 'debit']['Amount'].sum()
            
            with col1:
                st.metric("Total Credits", f"₹{total_credits:,.2f}")
            with col2:
                st.metric("Total Debits", f"₹{total_debits:,.2f}")
            with col3:
                st.metric("Net Amount", f"₹{total_credits - total_debits:,.2f}")
            with col4:
                avg_transaction = filtered_data['Amount'].mean()
                st.metric("Average Transaction", f"₹{avg_transaction:,.2f}")
            
            # Quick category breakdown
            st.subheader("Category Breakdown (Filtered Data)")
            spending_data = filtered_data[filtered_data['Type'] == 'debit']
            if not spending_data.empty:
                category_breakdown = spending_data.groupby('Category')['Amount'].sum().sort_values(ascending=False)
                
                # Create bar chart
                fig = px.bar(
                    x=category_breakdown.values,
                    y=category_breakdown.index,
                    orientation='h',
                    title='Spending by Category (Filtered Period)',
                    labels={'x': 'Amount (₹)', 'y': 'Category'}
                )
                st.plotly_chart(fig, use_container_width=True)
                
                # Show top categories
                st.write("**Top Spending Categories:**")
                for i, (cat, amount) in enumerate(category_breakdown.head(5).items(), 1):
                    percentage = (amount / total_debits) * 100
                    st.write(f"{i}. **{cat}**: ₹{amount:,.0f} ({percentage:.1f}%)")
            
            # Display filtered data
            st.subheader("Filtered Transactions")
            st.dataframe(filtered_data[['Date', 'Account', 'Type', 'Amount', 'Description', 'Category', 'For_Whom']], 
                        use_container_width=True, height=300)
    
    with tab2:
        st.subheader("📊 Comprehensive Category Analysis")
        st.caption("Inspired by category_analysis.py - Deep dive into spending patterns")
        
        # Analysis like category_analysis.py
        spending_df = dashboard.active_df[dashboard.active_df['Type'] == 'debit'].copy()
        
        if not spending_df.empty:
            # Category spending analysis
            category_spending = spending_df.groupby('Category')['Amount'].agg(['sum', 'count', 'mean']).round(2)
            category_spending.columns = ['Total_Amount', 'Transaction_Count', 'Average_Amount']
            category_spending = category_spending.sort_values('Total_Amount', ascending=False)
            
            # For_Whom analysis
            for_whom_spending = spending_df.groupby('For_Whom')['Amount'].agg(['sum', 'count', 'mean']).round(2)
            for_whom_spending.columns = ['Total_Amount', 'Transaction_Count', 'Average_Amount']
            for_whom_spending = for_whom_spending.sort_values('Total_Amount', ascending=False)
            
            col1, col2 = st.columns(2)
            
            with col1:
                st.write("**Top Spending Categories**")
                # Enhanced display with insights
                total_spending = spending_df['Amount'].sum()
                
                for i, (category, data) in enumerate(category_spending.head(8).iterrows(), 1):
                    percentage = (data['Total_Amount'] / total_spending) * 100
                    avg_per_transaction = data['Average_Amount']
                    
                    # Color coding based on percentage
                    color = "🔴" if percentage > 20 else "🟡" if percentage > 10 else "🟢"
                    
                    st.write(f"{color} **{i}. {category}**")
                    st.write(f"   ₹{data['Total_Amount']:,.0f} ({percentage:.1f}%) | {int(data['Transaction_Count'])} transactions | Avg: ₹{avg_per_transaction:,.0f}")
            
            with col2:
                st.write("**Spending by Beneficiary**")
                for i, (for_whom, data) in enumerate(for_whom_spending.head(6).iterrows(), 1):
                    percentage = (data['Total_Amount'] / total_spending) * 100
                    
                    # Emoji based on beneficiary
                    emoji = "👤" if for_whom == "Self" else "👨‍👩‍👧‍👦" if for_whom == "Family" else "👥" if for_whom == "Friends" else "💼"
                    
                    st.write(f"{emoji} **{i}. {for_whom}**")
                    st.write(f"   ₹{data['Total_Amount']:,.0f} ({percentage:.1f}%) | {int(data['Transaction_Count'])} transactions")
            
            # Monthly spending trends
            st.subheader("Monthly Spending Trends")
            spending_df['YearMonth'] = spending_df['Date'].dt.to_period('M')
            monthly_spending = spending_df.groupby('YearMonth')['Amount'].sum().reset_index()
            monthly_spending['YearMonth'] = monthly_spending['YearMonth'].astype(str)
            
            fig = px.line(monthly_spending, x='YearMonth', y='Amount',
                         title='Monthly Spending Trend',
                         markers=True)
            fig.update_xaxis(tickangle=45)
            st.plotly_chart(fig, use_container_width=True)
            
            # Category distribution pie chart
            st.subheader("Spending Distribution")
            top_categories = category_spending.head(8)
            
            fig_pie = px.pie(
                values=top_categories['Total_Amount'],
                names=top_categories.index,
                title='Top 8 Categories - Spending Distribution'
            )
            st.plotly_chart(fig_pie, use_container_width=True)
            
            # Insights and recommendations
            st.subheader("💡 Spending Insights")
            
            # Self vs Others analysis
            self_spending = for_whom_spending.loc['Self', 'Total_Amount'] if 'Self' in for_whom_spending.index else 0
            others_spending = total_spending - self_spending
            self_percentage = (self_spending / total_spending) * 100 if total_spending > 0 else 0
            
            col1, col2, col3 = st.columns(3)
            with col1:
                st.metric("Self Spending", f"₹{self_spending:,.0f}", f"{self_percentage:.1f}%")
            with col2:
                st.metric("Others Spending", f"₹{others_spending:,.0f}", f"{100-self_percentage:.1f}%")
            with col3:
                avg_monthly = monthly_spending['Amount'].mean() if not monthly_spending.empty else 0
                st.metric("Avg Monthly Spending", f"₹{avg_monthly:,.0f}")
            
            # Top insights
            st.write("**Key Insights:**")
            
            # Find high-frequency categories
            frequent_categories = category_spending[category_spending['Transaction_Count'] >= 10].head(3)
            if not frequent_categories.empty:
                st.write(f"🔄 **Most Frequent**: {', '.join(frequent_categories.index)} (10+ transactions each)")
            
            # Find high-average categories
            high_avg_categories = category_spending[category_spending['Average_Amount'] > 2000].head(3)
            if not high_avg_categories.empty:
                st.write(f"💰 **High Value**: {', '.join(high_avg_categories.index)} (₹2000+ average)")
            
            # Find optimization opportunities
            top_3_categories = category_spending.head(3)
            total_top_3 = top_3_categories['Total_Amount'].sum()
            top_3_percentage = (total_top_3 / total_spending) * 100
            st.write(f"🎯 **Optimization Focus**: Top 3 categories account for {top_3_percentage:.1f}% of spending")
            
        else:
            st.info("No spending data available for category analysis")
    
    with tab3:
        st.subheader("💰 Balance Analysis Dashboard")
        st.caption("Inspired by balance_analysis.py - Track balance trends over time")
        
        # Balance analysis like balance_analysis.py
        if not dashboard.active_df.empty:
            # Calculate balance over time for each account
            balance_data = []
            
            for account in dashboard.accounts:
                account_data = dashboard.active_df[dashboard.active_df['Account'] == account].sort_values('Date')
                if not account_data.empty:
                    for _, row in account_data.iterrows():
                        balance_data.append({
                            'Date': row['Date'],
                            'Account': account,
                            'Balance': row['Balance'],
                            'Transaction_Amount': row['Amount'],
                            'Transaction_Type': row['Type']
                        })
            
            if balance_data:
                balance_df = pd.DataFrame(balance_data)
                
                # Create balance trend charts
                fig = make_subplots(
                    rows=3, cols=1,
                    subplot_titles=('RBL Account Balance', 'Axis Account Balance', 'Combined Net Worth'),
                    vertical_spacing=0.08
                )
                
                # RBL balance
                rbl_data = balance_df[balance_df['Account'] == 'RBL']
                if not rbl_data.empty:
                    fig.add_trace(go.Scatter(
                        x=rbl_data['Date'], y=rbl_data['Balance'],
                        mode='lines+markers', name='RBL Balance',
                        line=dict(color='#2E86AB', width=2),
                        hovertemplate='Date: %{x}<br>Balance: ₹%{y:,.0f}<extra></extra>'
                    ), row=1, col=1)
                
                # Axis balance
                axis_data = balance_df[balance_df['Account'] == 'Axis']
                if not axis_data.empty:
                    fig.add_trace(go.Scatter(
                        x=axis_data['Date'], y=axis_data['Balance'],
                        mode='lines+markers', name='Axis Balance',
                        line=dict(color='#A23B72', width=2),
                        hovertemplate='Date: %{x}<br>Balance: ₹%{y:,.0f}<extra></extra>'
                    ), row=2, col=1)
                
                # Combined net worth
                daily_balances = balance_df.groupby('Date').agg({
                    'Balance': 'last'  # Get last balance of each day for each account
                }).reset_index()
                
                # Calculate total net worth by getting latest balance for each account on each date
                net_worth_data = []
                for date in balance_df['Date'].unique():
                    day_data = balance_df[balance_df['Date'] == date]
                    total_balance = 0
                    for account in dashboard.accounts:
                        account_day_data = day_data[day_data['Account'] == account]
                        if not account_day_data.empty:
                            total_balance += account_day_data.iloc[-1]['Balance']  # Last transaction of the day
                    
                    net_worth_data.append({'Date': date, 'Net_Worth': total_balance})
                
                net_worth_df = pd.DataFrame(net_worth_data).sort_values('Date')
                
                if not net_worth_df.empty:
                    fig.add_trace(go.Scatter(
                        x=net_worth_df['Date'], y=net_worth_df['Net_Worth'],
                        mode='lines+markers', name='Net Worth',
                        fill='tonexty', line=dict(color='#F18F01', width=3),
                        hovertemplate='Date: %{x}<br>Net Worth: ₹%{y:,.0f}<extra></extra>'
                    ), row=3, col=1)
                
                fig.update_layout(height=800, showlegend=True, 
                                title_text="Balance Analysis Over Time")
                st.plotly_chart(fig, use_container_width=True)
                
                # Balance statistics
                st.subheader("Balance Statistics")
                
                if not net_worth_df.empty:
                    current_net_worth = net_worth_df.iloc[-1]['Net_Worth']
                    max_net_worth = net_worth_df['Net_Worth'].max()
                    min_net_worth = net_worth_df['Net_Worth'].min()
                    avg_net_worth = net_worth_df['Net_Worth'].mean()
                    
                    col1, col2, col3, col4 = st.columns(4)
                    
                    with col1:
                        st.metric("Current Net Worth", f"₹{current_net_worth:,.0f}")
                    with col2:
                        st.metric("Highest Net Worth", f"₹{max_net_worth:,.0f}")
                    with col3:
                        st.metric("Lowest Net Worth", f"₹{min_net_worth:,.0f}")
                    with col4:
                        st.metric("Average Net Worth", f"₹{avg_net_worth:,.0f}")
                
                # Account-wise statistics
                st.subheader("Account-wise Statistics")
                
                for account in dashboard.accounts:
                    account_balances = balance_df[balance_df['Account'] == account]
                    if not account_balances.empty:
                        current_balance = account_balances.iloc[-1]['Balance']
                        max_balance = account_balances['Balance'].max()
                        min_balance = account_balances['Balance'].min()
                        
                        st.write(f"**{account} Account:**")
                        col1, col2, col3 = st.columns(3)
                        with col1:
                            st.write(f"Current: ₹{current_balance:,.0f}")
                        with col2:
                            st.write(f"Peak: ₹{max_balance:,.0f}")
                        with col3:
                            st.write(f"Low: ₹{min_balance:,.0f}")
            else:
                st.info("No balance data available for analysis")
        else:
            st.info("No transaction data available for balance analysis")
    
    with tab4:
        st.subheader("🧳 Trip & Special Expense Analysis")
        st.caption("Inspired by trip_expense_analysis.py - Track specific expense periods")
        
        # Trip analysis interface
        col1, col2 = st.columns(2)
        
        with col1:
            st.write("**Trip/Event Analysis**")
            trip_start = st.date_input("Trip/Event Start Date", value=datetime.now().date() - timedelta(days=30))
            trip_end = st.date_input("Trip/Event End Date", value=datetime.now().date())
            
        with col2:
            st.write("**Analysis Settings**")
            include_before = st.number_input("Include days before (for bookings)", value=14, min_value=0, max_value=30)
            include_after = st.number_input("Include days after (for settlements)", value=30, min_value=0, max_value=60)
        
        if st.button("🔍 Analyze Trip/Event Expenses"):
            # Analysis period
            analysis_start = trip_start - timedelta(days=include_before)
            analysis_end = trip_end + timedelta(days=include_after)
            
            # Filter transactions
            trip_period_data = dashboard.active_df[
                (dashboard.active_df['Date'] >= pd.to_datetime(analysis_start)) &
                (dashboard.active_df['Date'] <= pd.to_datetime(analysis_end))
            ].copy()
            
            if not trip_period_data.empty:
                st.success(f"Found {len(trip_period_data)} transactions in analysis period")
                
                # Categorize by time periods
                pre_trip = trip_period_data[trip_period_data['Date'] < pd.to_datetime(trip_start)]
                during_trip = trip_period_data[
                    (trip_period_data['Date'] >= pd.to_datetime(trip_start)) &
                    (trip_period_data['Date'] <= pd.to_datetime(trip_end))
                ]
                post_trip = trip_period_data[trip_period_data['Date'] > pd.to_datetime(trip_end)]
                
                # Summary by period
                st.subheader("Expense Breakdown by Period")
                
                periods = [
                    ("Pre-Trip/Event (Bookings)", pre_trip),
                    ("During Trip/Event", during_trip),
                    ("Post-Trip/Event (Settlements)", post_trip)
                ]
                
                col1, col2, col3 = st.columns(3)
                cols = [col1, col2, col3]
                
                total_expenses = 0
                total_income = 0
                
                for i, (period_name, period_data) in enumerate(periods):
                    expenses = period_data[period_data['Type'] == 'debit']['Amount'].sum()
                    income = period_data[period_data['Type'] == 'credit']['Amount'].sum()
                    net = income - expenses
                    count = len(period_data)
                    
                    total_expenses += expenses
                    total_income += income
                    
                    with cols[i]:
                        st.write(f"**{period_name}**")
                        st.metric("Transactions", count)
                        st.metric("Expenses", f"₹{expenses:,.0f}")
                        st.metric("Income", f"₹{income:,.0f}")
                        st.metric("Net", f"₹{net:,.0f}")
                
                # Overall trip summary
                st.subheader("Overall Trip/Event Summary")
                net_expense = total_expenses - total_income
                
                col1, col2, col3 = st.columns(3)
                with col1:
                    st.metric("Total Expenses", f"₹{total_expenses:,.0f}")
                with col2:
                    st.metric("Total Income/Refunds", f"₹{total_income:,.0f}")
                with col3:
                    st.metric("Net Expense", f"₹{net_expense:,.0f}")
                
                # Category breakdown for trip
                trip_spending = trip_period_data[trip_period_data['Type'] == 'debit']
                if not trip_spending.empty:
                    category_trip_spending = trip_spending.groupby('Category')['Amount'].sum().sort_values(ascending=False)
                    
                    st.subheader("Category-wise Trip Expenses")
                    
                    # Bar chart
                    fig = px.bar(
                        x=category_trip_spending.values,
                        y=category_trip_spending.index,
                        orientation='h',
                        title='Expenses by Category During Analysis Period'
                    )
                    st.plotly_chart(fig, use_container_width=True)
                    
                    # Detailed breakdown
                    st.write("**Detailed Category Breakdown:**")
                    for category, amount in category_trip_spending.items():
                        percentage = (amount / total_expenses) * 100 if total_expenses > 0 else 0
                        st.write(f"• **{category}**: ₹{amount:,.0f} ({percentage:.1f}%)")
                
                # Show all transactions in the period
                st.subheader("All Transactions in Analysis Period")
                display_trip_data = trip_period_data[['Date', 'Account', 'Type', 'Amount', 'Description', 'Category', 'For_Whom']].copy()
                
                # Add period indicator
                display_trip_data['Period'] = display_trip_data['Date'].apply(
                    lambda x: "Pre-Trip" if x < pd.to_datetime(trip_start) 
                    else "During Trip" if x <= pd.to_datetime(trip_end) 
                    else "Post-Trip"
                )
                
                st.dataframe(display_trip_data, use_container_width=True, height=400)
                
            else:
                st.warning("No transactions found in the specified period")
        
        # Quick trip analysis suggestions
        st.write("**💡 Quick Analysis Suggestions:**")
        st.write("• Set trip dates to analyze vacation or business trip expenses")
        st.write("• Include booking period (1-2 weeks before) to capture advance payments")
        st.write("• Include settlement period (2-4 weeks after) for reimbursements and shared expenses")
        st.write("• Look for 'Travel' category transactions and 'Friends' beneficiaries for trip expenses")
        st.write("• Use 'For_Whom=Friends' to identify shared expenses during trips")

if __name__ == "__main__":
    main()
