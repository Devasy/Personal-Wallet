#!/usr/bin/env python3
"""
SMS Transaction LLM Training Data Processor

This utility processes CSV files exported from the Personal Wallet app
and prepares them for LLM training using models like Gemma 3:4b.

Usage:
    python sms_llm_processor.py --input exported_sms.csv --output training_data.json
    python sms_llm_processor.py --analyze exported_sms.csv
    python sms_llm_processor.py --label exported_sms.csv --model gemma:4b
"""

import csv
import json
import argparse
import pandas as pd
import numpy as np
from pathlib import Path
from datetime import datetime
from collections import Counter, defaultdict
import re
from typing import Dict, List, Any, Optional, Tuple

class SMSTransactionProcessor:
    """Processor for SMS transaction data for LLM training."""
    
    # Predefined categories with keywords
    CATEGORY_KEYWORDS = {
        'FOOD': ['zomato', 'swiggy', 'food', 'restaurant', 'cafe', 'pizza', 'delivery', 'mcdonalds', 'kfc', 'dominos'],
        'SHOPPING': ['amazon', 'flipkart', 'myntra', 'shopping', 'purchase', 'order', 'store', 'mall', 'retail'],
        'TRANSPORTATION': ['uber', 'ola', 'rapido', 'taxi', 'metro', 'fuel', 'petrol', 'diesel', 'car', 'bike'],
        'ENTERTAINMENT': ['netflix', 'prime', 'spotify', 'movie', 'cinema', 'game', 'youtube', 'music', 'subscription'],
        'UTILITIES': ['electricity', 'water', 'gas', 'internet', 'broadband', 'utility', 'phone', 'mobile', 'wifi'],
        'HEALTHCARE': ['medical', 'hospital', 'pharmacy', 'doctor', 'medicine', 'health', 'clinic', 'treatment'],
        'EDUCATION': ['school', 'college', 'course', 'book', 'education', 'fees', 'tuition', 'study', 'university'],
        'INVESTMENT': ['mutual', 'fund', 'sip', 'insurance', 'policy', 'investment', 'stocks', 'shares', 'fd'],
        'SALARY': ['salary', 'pay', 'bonus', 'increment', 'wage', 'payroll', 'income'],
        'CASH': ['atm', 'cash', 'withdrawal'],
        'TRANSFER': ['transfer', 'upi', 'friend', 'family', 'person', 'p2p'],
        'BILLS': ['bill', 'emi', 'loan', 'credit', 'payment', 'dues'],
        'TRAVEL': ['flight', 'hotel', 'booking', 'travel', 'trip', 'vacation', 'train', 'bus'],
        'GROCERY': ['grocery', 'supermarket', 'vegetables', 'milk', 'store', 'bigbasket', 'grofers'],
    }

    def __init__(self):
        self.data = None
        self.processed_data = []
        
    def load_csv(self, file_path: str) -> pd.DataFrame:
        """Load CSV file exported from the app."""
        try:
            self.data = pd.read_csv(file_path)
            print(f"Loaded {len(self.data)} records from {file_path}")
            return self.data
        except Exception as e:
            print(f"Error loading CSV: {e}")
            raise

    def analyze_data(self) -> Dict[str, Any]:
        """Analyze the loaded data and provide insights."""
        if self.data is None:
            raise ValueError("No data loaded. Call load_csv() first.")
        
        analysis = {
            'total_records': len(self.data),
            'date_range': {
                'start': self.data['SMS_TIMESTAMP'].min(),
                'end': self.data['SMS_TIMESTAMP'].max()
            },
            'debit_credit_distribution': self.data['PREDICTED_DEBIT_CREDIT'].value_counts().to_dict(),
            'category_distribution': self.data['PREDICTED_CATEGORY'].value_counts().to_dict(),
            'bank_distribution': self.data['PARSED_BANK_TYPE'].value_counts().to_dict(),
            'confidence_stats': {
                'mean': float(self.data['PARSED_CONFIDENCE'].mean()),
                'std': float(self.data['PARSED_CONFIDENCE'].std()),
                'high_confidence': len(self.data[self.data['PARSED_CONFIDENCE'] >= 0.8]),
                'medium_confidence': len(self.data[(self.data['PARSED_CONFIDENCE'] >= 0.5) & (self.data['PARSED_CONFIDENCE'] < 0.8)]),
                'low_confidence': len(self.data[self.data['PARSED_CONFIDENCE'] < 0.5])
            },
            'missing_data': {
                'missing_amounts': self.data['PARSED_AMOUNT'].isna().sum(),
                'missing_accounts': (self.data['PREDICTED_ACCOUNT_LAST4'] == 'UNKNOWN').sum(),
                'needs_review': (self.data['REQUIRES_REVIEW'] == 'true').sum()
            },
            'quality_score': self._calculate_quality_score()
        }
        
        return analysis

    def _calculate_quality_score(self) -> float:
        """Calculate overall data quality score (0-100)."""
        if self.data is None:
            return 0.0
        
        scores = []
        
        # Completeness score
        complete_records = len(self.data[
            (self.data['PARSED_AMOUNT'].notna()) & 
            (self.data['PREDICTED_ACCOUNT_LAST4'] != 'UNKNOWN') &
            (self.data['PREDICTED_DEBIT_CREDIT'] != 'UNKNOWN')
        ])
        completeness = (complete_records / len(self.data)) * 100
        scores.append(completeness)
        
        # Confidence score
        high_conf = len(self.data[self.data['PARSED_CONFIDENCE'] >= 0.7])
        confidence_score = (high_conf / len(self.data)) * 100
        scores.append(confidence_score)
        
        # Balance score (debit/credit distribution)
        debit_count = (self.data['PREDICTED_DEBIT_CREDIT'] == 'DEBIT').sum()
        total_typed = (self.data['PREDICTED_DEBIT_CREDIT'] != 'UNKNOWN').sum()
        if total_typed > 0:
            debit_ratio = debit_count / total_typed
            balance_score = 100 - abs(debit_ratio - 0.5) * 200  # Penalize imbalance
            scores.append(max(0, balance_score))
        
        return np.mean(scores)

    def enhance_categories(self) -> None:
        """Enhance category prediction using keyword matching."""
        if self.data is None:
            raise ValueError("No data loaded.")
        
        enhanced_categories = []
        
        for _, row in self.data.iterrows():
            sms_body = str(row['SMS_BODY']).lower()
            merchant = str(row['PARSED_MERCHANT']).lower()
            current_category = row['PREDICTED_CATEGORY']
            
            # If current category is OTHERS or UNKNOWN, try to predict better
            if current_category in ['OTHERS', 'UNKNOWN', '']:
                predicted_category = self._predict_category_from_text(sms_body, merchant)
                enhanced_categories.append(predicted_category)
            else:
                enhanced_categories.append(current_category)
        
        self.data['ENHANCED_CATEGORY'] = enhanced_categories
        print(f"Enhanced categories for {len(self.data)} records")

    def _predict_category_from_text(self, sms_body: str, merchant: str) -> str:
        """Predict category from SMS text and merchant name."""
        text = f"{sms_body} {merchant}".lower()
        
        category_scores = {}
        
        for category, keywords in self.CATEGORY_KEYWORDS.items():
            score = sum(1 for keyword in keywords if keyword in text)
            if score > 0:
                category_scores[category] = score
        
        if category_scores:
            return max(category_scores, key=category_scores.get)
        
        return 'OTHERS'

    def extract_account_numbers(self) -> None:
        """Extract and normalize account numbers from SMS text."""
        if self.data is None:
            raise ValueError("No data loaded.")
        
        extracted_accounts = []
        
        for _, row in self.data.iterrows():
            sms_body = str(row['SMS_BODY'])
            current_account = row['PREDICTED_ACCOUNT_LAST4']
            
            if current_account == 'UNKNOWN':
                extracted = self._extract_account_from_sms(sms_body)
                extracted_accounts.append(extracted)
            else:
                extracted_accounts.append(current_account)
        
        self.data['ENHANCED_ACCOUNT_LAST4'] = extracted_accounts

    def _extract_account_from_sms(self, sms_body: str) -> str:
        """Extract account last 4 digits from SMS body."""
        patterns = [
            r'a/c\s+[Xx]*(\d{4})',
            r'account\s+[Xx]*(\d{4})',
            r'ending\s+(\d{4})',
            r'[Xx]{2,}(\d{4})',
            r'(\d{4})\s*(?:is|on|at|for)',
            r'card\s+[Xx]*(\d{4})',
        ]
        
        for pattern in patterns:
            match = re.search(pattern, sms_body, re.IGNORECASE)
            if match:
                return match.group(1)
        
        return 'UNKNOWN'

    def prepare_for_llm_training(self, output_file: str, format_type: str = 'json') -> None:
        """Prepare data for LLM training in specified format."""
        if self.data is None:
            raise ValueError("No data loaded.")
        
        # Use enhanced data if available
        category_col = 'ENHANCED_CATEGORY' if 'ENHANCED_CATEGORY' in self.data.columns else 'PREDICTED_CATEGORY'
        account_col = 'ENHANCED_ACCOUNT_LAST4' if 'ENHANCED_ACCOUNT_LAST4' in self.data.columns else 'PREDICTED_ACCOUNT_LAST4'
        
        training_data = []
        
        for _, row in self.data.iterrows():
            sample = {
                'id': row['SMS_ID'],
                'input': row['SMS_BODY'],
                'labels': {
                    'debit_credit': row['PREDICTED_DEBIT_CREDIT'],
                    'account_last4': row[account_col],
                    'category': row[category_col]
                },
                'metadata': {
                    'sender': row['SENDER'],
                    'timestamp': row['SMS_TIMESTAMP'],
                    'confidence': float(row['PARSED_CONFIDENCE']) if pd.notna(row['PARSED_CONFIDENCE']) else 0.0,
                    'amount': float(row['PARSED_AMOUNT']) if pd.notna(row['PARSED_AMOUNT']) else None,
                    'bank_type': row['PARSED_BANK_TYPE'],
                    'requires_review': row['REQUIRES_REVIEW'] == 'true'
                }
            }
            training_data.append(sample)
        
        if format_type.lower() == 'json':
            self._save_json_training_data(training_data, output_file)
        elif format_type.lower() == 'csv':
            self._save_csv_training_data(training_data, output_file)
        else:
            raise ValueError("format_type must be 'json' or 'csv'")

    def _save_json_training_data(self, training_data: List[Dict], output_file: str) -> None:
        """Save training data in JSON format."""
        output = {
            'metadata': {
                'created_at': datetime.now().isoformat(),
                'total_samples': len(training_data),
                'categories': list(self.CATEGORY_KEYWORDS.keys()) + ['OTHERS'],
                'format_version': '1.0',
                'source': 'sms_transaction_processor'
            },
            'samples': training_data
        }
        
        with open(output_file, 'w', encoding='utf-8') as f:
            json.dump(output, f, indent=2, ensure_ascii=False)
        
        print(f"Saved {len(training_data)} training samples to {output_file}")

    def _save_csv_training_data(self, training_data: List[Dict], output_file: str) -> None:
        """Save training data in CSV format for easy viewing."""
        flattened_data = []
        
        for sample in training_data:
            flat_sample = {
                'id': sample['id'],
                'input_text': sample['input'],
                'debit_credit': sample['labels']['debit_credit'],
                'account_last4': sample['labels']['account_last4'],
                'category': sample['labels']['category'],
                'sender': sample['metadata']['sender'],
                'timestamp': sample['metadata']['timestamp'],
                'confidence': sample['metadata']['confidence'],
                'amount': sample['metadata']['amount'],
                'bank_type': sample['metadata']['bank_type'],
                'requires_review': sample['metadata']['requires_review']
            }
            flattened_data.append(flat_sample)
        
        df = pd.DataFrame(flattened_data)
        df.to_csv(output_file, index=False)
        
        print(f"Saved {len(training_data)} training samples to {output_file}")

    def generate_data_quality_report(self, output_file: str) -> None:
        """Generate a comprehensive data quality report."""
        if self.data is None:
            raise ValueError("No data loaded.")
        
        analysis = self.analyze_data()
        
        report = f"""
# SMS Transaction Data Quality Report

Generated on: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}

## Dataset Overview
- Total Records: {analysis['total_records']:,}
- Date Range: {analysis['date_range']['start']} to {analysis['date_range']['end']}
- Quality Score: {analysis['quality_score']:.1f}/100

## Transaction Type Distribution
"""
        
        for trans_type, count in analysis['debit_credit_distribution'].items():
            percentage = (count / analysis['total_records']) * 100
            report += f"- {trans_type}: {count:,} ({percentage:.1f}%)\n"
        
        report += "\n## Category Distribution\n"
        for category, count in sorted(analysis['category_distribution'].items(), key=lambda x: x[1], reverse=True):
            percentage = (count / analysis['total_records']) * 100
            report += f"- {category}: {count:,} ({percentage:.1f}%)\n"
        
        report += f"""
## Data Quality Metrics
- High Confidence (≥0.8): {analysis['confidence_stats']['high_confidence']:,}
- Medium Confidence (0.5-0.8): {analysis['confidence_stats']['medium_confidence']:,}
- Low Confidence (<0.5): {analysis['confidence_stats']['low_confidence']:,}
- Missing Amounts: {analysis['missing_data']['missing_amounts']:,}
- Missing Account Numbers: {analysis['missing_data']['missing_accounts']:,}
- Requires Review: {analysis['missing_data']['needs_review']:,}

## Recommendations
"""
        
        # Generate recommendations
        recommendations = self._generate_recommendations(analysis)
        for rec in recommendations:
            report += f"- {rec}\n"
        
        with open(output_file, 'w', encoding='utf-8') as f:
            f.write(report)
        
        print(f"Data quality report saved to {output_file}")

    def _generate_recommendations(self, analysis: Dict[str, Any]) -> List[str]:
        """Generate recommendations based on data analysis."""
        recommendations = []
        
        # Check category balance
        total_categorized = sum(analysis['category_distribution'].values())
        for category, count in analysis['category_distribution'].items():
            percentage = (count / total_categorized) * 100
            if percentage < 3:
                recommendations.append(f"Category '{category}' is underrepresented ({percentage:.1f}%). Consider collecting more samples.")
        
        # Check debit/credit balance
        debit_count = analysis['debit_credit_distribution'].get('DEBIT', 0)
        total_typed = sum(analysis['debit_credit_distribution'].values())
        if total_typed > 0:
            debit_percentage = (debit_count / total_typed) * 100
            if debit_percentage < 30 or debit_percentage > 70:
                recommendations.append(f"Debit/Credit distribution is imbalanced ({debit_percentage:.1f}% debit). Consider balancing the dataset.")
        
        # Check data quality
        if analysis['confidence_stats']['low_confidence'] > analysis['total_records'] * 0.2:
            recommendations.append("High number of low-confidence records. Consider manual review and relabeling.")
        
        if analysis['missing_data']['missing_accounts'] > analysis['total_records'] * 0.1:
            recommendations.append("Many records have missing account numbers. Improve account extraction patterns.")
        
        if analysis['quality_score'] < 70:
            recommendations.append("Overall data quality is below 70%. Consider data cleaning and enhancement.")
        
        return recommendations


def main():
    parser = argparse.ArgumentParser(description='SMS Transaction LLM Training Data Processor')
    parser.add_argument('--input', required=True, help='Input CSV file path')
    parser.add_argument('--output', help='Output file path')
    parser.add_argument('--format', choices=['json', 'csv'], default='json', help='Output format')
    parser.add_argument('--analyze', action='store_true', help='Analyze data and show statistics')
    parser.add_argument('--enhance', action='store_true', help='Enhance categories and account extraction')
    parser.add_argument('--report', help='Generate data quality report to specified file')
    
    args = parser.parse_args()
    
    processor = SMSTransactionProcessor()
    
    # Load data
    print(f"Loading data from {args.input}...")
    processor.load_csv(args.input)
    
    # Enhance data if requested
    if args.enhance:
        print("Enhancing categories...")
        processor.enhance_categories()
        print("Enhancing account extraction...")
        processor.extract_account_numbers()
    
    # Analyze data if requested
    if args.analyze:
        print("\n=== Data Analysis ===")
        analysis = processor.analyze_data()
        
        print(f"Total Records: {analysis['total_records']:,}")
        print(f"Quality Score: {analysis['quality_score']:.1f}/100")
        print(f"\nDebit/Credit Distribution:")
        for trans_type, count in analysis['debit_credit_distribution'].items():
            print(f"  {trans_type}: {count:,}")
        
        print(f"\nTop Categories:")
        sorted_categories = sorted(analysis['category_distribution'].items(), key=lambda x: x[1], reverse=True)
        for category, count in sorted_categories[:10]:
            print(f"  {category}: {count:,}")
    
    # Generate report if requested
    if args.report:
        print(f"\nGenerating data quality report...")
        processor.generate_data_quality_report(args.report)
    
    # Prepare training data if output specified
    if args.output:
        print(f"\nPreparing training data in {args.format} format...")
        processor.prepare_for_llm_training(args.output, args.format)
        print(f"Training data saved to {args.output}")


if __name__ == '__main__':
    main()