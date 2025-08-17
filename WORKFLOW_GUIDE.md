# Quick Workflow Guide - Personal Wallet Dashboard

## 🚀 Fast Track: Common Workflows

### Workflow 1: Annotate Unlabeled Transactions (5-10 minutes)

```
📊 Dashboard → 🏷️ Annotate Transactions
↓
⚡ Click "Show Only Unlabeled" 
↓
🔧 Select multiple transactions for bulk edit
↓
✏️ Set category (e.g., "Food", "Transport") → Apply Category
↓
✅ Success! Continue with next batch
↓
🔄 Results automatically update - keep going!
```

**Pro Tips:**
- Use bulk operations for similar transactions (same merchant, amount range)
- Filters persist - no need to re-apply after each update
- Check workflow stats at top to track progress

### Workflow 2: Find and Mark Reimbursements (10-15 minutes)

```
📊 Dashboard → 💰 Reimbursement Pairs
↓
🔍 Set parameters: 7 days window, ₹1.00 tolerance
↓
🔍 Click "Find Reimbursement Pairs"
↓
📋 Review suggested pairs (sorted by confidence)
↓
✅ Click "Mark as Reimbursement Pair" for each valid pair
↓
🎯 Results update automatically - continue with next pair
↓
🗑️ Click "Clear Search Results" when done
```

**Pro Tips:**
- High confidence pairs are listed first
- Marked pairs disappear automatically from the list
- Check UPI recipient names for matching
- Use manual marking for edge cases

### Workflow 3: Detect Account Transfers (5 minutes)

```
📊 Dashboard → 🔄 Transfer Management
↓
🔍 Set parameters: 1-2 days window, ₹0.01 tolerance  
↓
🔍 Click "Run Transfer Detection"
↓
📋 Review detected transfer pairs
↓
✅ Click "Mark as Transfer Pair" for legitimate transfers
↓
🎯 Results update automatically - continue reviewing
↓
🗑️ Click "Clear Search Results" when done
```

**Pro Tips:**
- Tight tolerance catches exact amount matches
- Look for NEFT/RTGS/IMPS keywords in descriptions
- Different accounts + opposite transaction types = likely transfer
- Manual marking available for missed cases

## 📋 Daily/Weekly Maintenance Routine

### Quick Daily Check (2-3 minutes)
1. **Load Dashboard** → Check recent transactions
2. **Run Transfer Detection** → Mark obvious transfers
3. **Quick Annotation** → Label any obvious categories

### Weekly Deep Clean (30-45 minutes)
1. **Reimbursement Sweep**:
   - Set 30-day window for comprehensive search
   - Mark all reimbursement pairs
   - Focus on UPI matches and close dates

2. **Category Cleanup**:
   - Filter by "Unknown" category
   - Bulk assign categories to similar transactions
   - Use transaction descriptions and amounts as hints

3. **Transfer Validation**:
   - Review all detected transfers
   - Check for missed account movements
   - Validate accuracy of automatic detection

4. **Data Export**:
   - Save changes to preserve work
   - Export processed data for backup

## 🎯 Efficiency Tips

### Speed Techniques
- **Keyboard focus**: Tab through form fields quickly
- **Pattern recognition**: Group similar transactions for bulk operations
- **Smart filtering**: Use amount ranges to focus on specific transaction types
- **Pagination awareness**: Remember your current page when navigating

### Quality Checks
- **Double-check transfers**: Ensure amounts match exactly
- **Verify reimbursements**: Confirm dates and participants make sense
- **Review categories**: Use consistent naming conventions
- **Validate UPI data**: Check recipient names for accuracy

### Time-Saving Shortcuts
- **Use Quick Actions**: "Show Only Unlabeled", "Show Only Debits"
- **Leverage Workflow Stats**: Track progress with real-time counters
- **Bulk Operations**: Select multiple transactions at once
- **Smart Defaults**: Let the system suggest likely categories

## 🔧 Advanced Techniques

### Custom Filtering Combinations
```
Category = "Unknown" + Type = "debit" + Amount > ₹1000
→ Focus on large unlabeled expenses

Account = "Axis" + Category = "Transfer" 
→ Review Axis account transfers specifically

Date range + UPI_Type = "P2A"
→ Analyze person-to-person payments in time period
```

### Smart Search Strategies
```
Reimbursements:
- Start with 3-day window, ₹0.01 tolerance for exact matches
- Expand to 7-day window, ₹5.00 tolerance for broader search
- Use 30-day window for comprehensive monthly review

Transfers:
- Use 1-day window for same-day transfers
- Check 2-day window for processing delays
- Manual review for unusual patterns
```

### Workflow Optimization
1. **Batch Processing**: Work on similar transaction types together
2. **Progressive Refinement**: Start with obvious cases, refine edge cases later
3. **Contextual Grouping**: Use date ranges to focus on specific periods
4. **Error Recovery**: Use "Reset All Filters" to start fresh if confused

## 🎯 Success Metrics

### Track Your Progress
- **Unlabeled Transactions**: Aim for <5% unknown category
- **Open Transactions**: Minimize unmatched items
- **Transfer Accuracy**: 100% of inter-account moves detected
- **Reimbursement Coverage**: All legitimate pairs marked

### Quality Indicators
- **Consistent Categories**: Use standardized naming
- **Complete UPI Data**: Recipient names populated
- **Accurate Dates**: Transaction timing makes sense
- **Balanced Accounts**: Credits and debits properly matched

---

**With these workflows, you can maintain clean, well-organized financial data with minimal time investment. The session state improvements ensure you never lose your place, making the annotation process smooth and efficient.**
