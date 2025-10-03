# SMS Export and LLM Training Implementation Summary

## Overview
This implementation creates a complete pipeline for exporting SMS transaction data from the Personal Wallet app and preparing it for LLM training to improve transaction classification.

## What Was Implemented

### 1. SMS Export Service (`sms_export_service.dart`)
A comprehensive service that exports detected SMS data in multiple formats:

**Features:**
- **CSV Export**: Structured export with all transaction fields
- **JSON Export**: Machine-readable format for processing
- **LLM Training Export**: Specially formatted for ML training
- **Phone Storage**: Saves files to phone's external storage
- **File Management**: List, view, and delete exported files

**Export Fields:**
- SMS metadata (ID, sender, body, timestamp)
- Parsed transaction data (amount, type, account, merchant, bank)
- Predictions (debit/credit, account last 4, category)
- Confidence scores and review flags

### 2. LLM Data Models (`llm_models.dart`)
Structured models for LLM integration:

**Key Models:**
- `LLMTransactionPrediction`: Result structure for LLM predictions
- `LLMTrainingSample`: Training data format
- `LLMModelConfig`: Model configuration and parameters
- `TransactionCategories`: Predefined categories with keywords

**Supported Categories:**
- FOOD, SHOPPING, TRANSPORTATION, ENTERTAINMENT
- UTILITIES, HEALTHCARE, EDUCATION, INVESTMENT
- SALARY, CASH, TRANSFER, BILLS, TRAVEL, GROCERY, OTHERS

### 3. CSV Processing Utility (`csv_processing_utility.dart`)
Utility for reading and processing exported CSV data:

**Features:**
- Parse exported CSV files back into structured data
- Convert to LLM training format
- Filter data by criteria (confidence, category, date range)
- Data quality analysis and reporting
- Augmentation suggestions

### 4. Enhanced UI (`sms_settings_screen.dart`)
Added export functionality to the SMS settings screen:

**New UI Features:**
- Export buttons for CSV, JSON, and LLM training formats
- Export options (date range, all data toggle)
- Recent exports management
- Success dialogs with next steps
- File management (view/delete exported files)

### 5. Python Processing Tool (`sms_llm_processor.py`)
Computer-side utility for advanced data processing:

**Features:**
- Load and analyze exported CSV files
- Enhanced category prediction using keyword matching
- Improved account number extraction
- Data quality scoring and reporting
- Generate training data in multiple formats
- Comprehensive analysis and recommendations

## Workflow

### Step 1: Export Data from App
1. Open SMS Settings in the Personal Wallet app
2. Navigate to the "Export SMS Data" section
3. Choose export format:
   - **CSV**: For analysis and processing
   - **JSON**: For programmatic access
   - **LLM Training**: Pre-formatted for ML training
4. Select date range or export all historical data
5. Files are saved to phone storage in `/SMS_Exports/` folder

### Step 2: Transfer to Computer
1. Connect phone to computer or use cloud sync
2. Locate exported files in the phone's storage
3. Copy CSV/JSON files to computer for processing

### Step 3: Process Data (One-time Setup)
Using the Python utility:

```bash
# Analyze data quality
python sms_llm_processor.py --input exported_sms.csv --analyze

# Enhance data and generate training format
python sms_llm_processor.py --input exported_sms.csv --output training_data.json --enhance

# Generate quality report
python sms_llm_processor.py --input exported_sms.csv --report quality_report.md
```

### Step 4: LLM Training and Labeling
1. Use enhanced data with local LLM models (Gemma 3:4b, etc.)
2. Generate labels for:
   - **DEBIT/CREDIT**: Transaction type classification
   - **ACCOUNT_LAST4**: Extract last 4 digits of account number
   - **CATEGORY**: Predict transaction category from predefined list
3. Create labeled dataset for training local models

### Step 5: Train Local Model
1. Use labeled data to train TensorFlow Lite models
2. Deploy models back to the app for local inference
3. Replace rule-based classification with ML-based predictions

## Technical Details

### Data Structure
The exported CSV contains these key fields:
- `SMS_BODY`: Raw SMS text for LLM input
- `PREDICTED_DEBIT_CREDIT`: Current debit/credit prediction
- `PREDICTED_ACCOUNT_LAST4`: Extracted account number
- `PREDICTED_CATEGORY`: Current category prediction
- `PARSED_CONFIDENCE`: Confidence score
- `REQUIRES_REVIEW`: Manual review flag

### File Locations
- **Android**: `/storage/emulated/0/Download/SMS_Exports/` or app external storage
- **iOS**: App documents directory with SMS_Exports subfolder
- **Export formats**: 
  - `sms_transactions_[timestamp].csv`
  - `sms_transactions_[timestamp].json`
  - `sms_llm_training_[timestamp].json`

### Permissions Required
- SMS permission for reading messages (already required)
- No additional storage permissions needed (uses app's accessible directories)

## Benefits

1. **Data Collection**: Systematically collect SMS transaction data
2. **Quality Analysis**: Understand data quality and gaps
3. **ML Training**: Prepare data for training custom models
4. **Local Inference**: Eventually run models locally on device
5. **Improved Accuracy**: Better transaction classification over time
6. **User Control**: Users can review and manage their data exports

## Next Steps

1. **Export Data**: Use the new export functionality to generate training data
2. **Analyze Quality**: Run Python utility to understand data distribution
3. **LLM Labeling**: Use local LLMs to generate high-quality labels
4. **Model Training**: Train TensorFlow Lite models for on-device inference
5. **Integration**: Integrate trained models back into the app

This implementation provides a complete foundation for improving SMS transaction parsing using machine learning while keeping user data private and secure.