# SMS Financial Transaction Labeling Guide

## Overview
This guide helps you use the CrewAI-based SMS labeler to identify financial transactions and extract key information using a local LLM (Gemma 3:4b).

## Prerequisites

### 1. Install Dependencies
```bash
pip install crewai pandas
```

### 2. Setup Local LLM (Ollama)
Make sure you have Ollama running locally with Gemma 3:4b model:

```bash
# Install Ollama (if not already installed)
# Visit: https://ollama.ai/

# Pull Gemma 3:4b model
ollama pull gemma2:4b

# Start Ollama service (if not running)
ollama serve
```

## Usage

### Basic Usage
Process your exported SMS CSV file:
```bash
python sms_crewai_labeler.py --input sms_transactions_1758034855862.csv --output labeled_data.json
```

### Test with Limited Records
For testing, process only first 10 records:
```bash
python sms_crewai_labeler.py --input sms_transactions_1758034855862.csv --output test_labeled.json --max-records 10
```

### Test Single SMS
Analyze a single SMS sample:
```bash
python sms_crewai_labeler.py --sample "Your a/c XX1234 is debited for Rs.500.00 on 15-09-25 for UPI transaction" --sender "VM-HDFC" --output dummy.json
```

### Custom Model
Use a different Ollama model:
```bash
python sms_crewai_labeler.py --input sms_data.csv --output labeled.json --model llama3:8b
```

## Output Format

The labeler generates JSON output with this structure:

```json
{
  "metadata": {
    "processed_at": "2025-09-16T10:30:00",
    "total_records": 1412,
    "financial_records": 245,
    "model_used": "ollama/gemma2:4b",
    "categories": ["FOOD", "SHOPPING", "TRANSPORTATION", ...]
  },
  "records": [
    {
      "sms_id": "4128",
      "sender": "VM-HDFC",
      "sms_body": "Your a/c XX1234 is debited for Rs.500.00...",
      "timestamp": "2025-02-07T21:23:10.388",
      "original_data": {
        "parsed_amount": "500.00",
        "parsed_transaction_type": "debit",
        ...
      },
      "llm_analysis": {
        "Financial": true,
        "metadata": {
          "TYPE": "DEBIT",
          "Account_last_4_digits": "1234",
          "Category": "SHOPPING",
          "Confidence": 0.95,
          "BALANCE_AFTER": null
        }
      }
    }
  ]
}
```

## Expected LLM Output Format

For each SMS, the LLM should return:

```json
{
  "Financial": true/false,
  "metadata": {
    "TYPE": "DEBIT/CREDIT or null",
    "Account_last_4_digits": "XXXX or null", 
    "Category": "category name or null",
    "Confidence": 0.0-1.0,
    "BALANCE_AFTER": "amount or null"
  }
}
```

## Categories

The following transaction categories are supported:
- **FOOD** - Food delivery, restaurants, cafes
- **SHOPPING** - E-commerce, retail purchases
- **TRANSPORTATION** - Uber, Ola, taxi, fuel, metro
- **ENTERTAINMENT** - Movies, games, subscriptions
- **UTILITIES** - Electricity, water, gas, internet
- **HEALTHCARE** - Medical, pharmacy, hospital
- **EDUCATION** - School fees, courses, books
- **INVESTMENT** - Mutual funds, stocks, insurance
- **SALARY** - Salary credit, bonus, income
- **CASH** - ATM withdrawals
- **TRANSFER** - Bank transfers, UPI to friends
- **BILLS** - Credit card bills, loan EMI
- **TRAVEL** - Flight, hotel, travel bookings
- **GROCERY** - Supermarket, grocery stores
- **INCOME** - Other income sources
- **OTHERS** - Miscellaneous transactions

## Financial vs Non-Financial Classification

### Financial SMS Examples ✅
- "Your a/c XX1234 is debited for Rs.500.00 on 15-09-25 for UPI transaction"
- "Rs.2000 credited to your account XX5678 on 16-09-25"
- "ATM withdrawal of Rs.1000 from XX9876 on 15-09-25"
- "UPI payment of Rs.150 to Amazon successful"

### Non-Financial SMS Examples ❌
- "Here are some pet friendly Italian restaurants..."
- "CREDUPI DO NOT COPY FORWARD OR SHARE THIS MESSAGE"
- "Calling for HDFC credit Card"
- "Your OTP is 123456"
- Restaurant recommendations
- Promotional messages

## Troubleshooting

### Common Issues

1. **Ollama not running**
   ```
   Error: connection refused
   Solution: Start Ollama with `ollama serve`
   ```

2. **Model not found**
   ```
   Error: model not found
   Solution: Pull model with `ollama pull gemma2:4b`
   ```

3. **JSON parsing errors**
   - The LLM might return malformed JSON
   - The script includes fallback handling
   - Check intermediate files for debugging

### Performance Tips

1. **Use smaller models for speed**: `gemma2:4b` is faster than `llama3:8b`
2. **Process in batches**: Use `--max-records` for testing
3. **Monitor progress**: Intermediate files are saved every 10 records
4. **GPU acceleration**: Use GPU-enabled Ollama for faster processing

## Monitoring Progress

The script provides real-time feedback:
```
Processing 1/1412: SMS ID 4128
  ✗ Non-financial SMS
Processing 2/1412: SMS ID 4104  
  ✗ Non-financial SMS
Processing 3/1412: SMS ID 3943
  ✓ Financial SMS detected: DEBIT - SHOPPING
```

Intermediate files are saved as:
- `labeled_data_temp_10.json`
- `labeled_data_temp_20.json`
- etc.

## Next Steps

After labeling:
1. **Review Results** - Check the accuracy of classifications
2. **Filter Data** - Extract only financial transactions
3. **Train Model** - Use labeled data to train a local TensorFlow Lite model
4. **Deploy** - Integrate the trained model back into your app

## Example Commands

```bash
# Quick test with 5 records
python sms_crewai_labeler.py --input sms_transactions_1758034855862.csv --output test.json --max-records 5

# Full processing
python sms_crewai_labeler.py --input sms_transactions_1758034855862.csv --output full_labeled.json

# Test specific SMS
python sms_crewai_labeler.py --sample "Rs.100 debited from XX1234" --sender "HDFC" --output test.json
```
