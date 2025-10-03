#!/usr/bin/env python3
"""
SMS Financial Transaction Labeler using CrewAI and Cloud LLM

This script processes exported SMS data and uses Gemini 2.5 Flash Lite
via CrewAI to classify financial transactions and extract key information.

Usage:
    python sms_crewai_labeler.py --input sms_data.csv --output labeled_data.json --api-key YOUR_API_KEY
"""

import argparse
import csv
import json
import pandas as pd
from datetime import datetime
from typing import Dict, List, Any, Optional
from crewai import Agent, Task, Crew, LLM
import re
import os

class SMSFinancialLabeler:
    """SMS Financial Transaction Labeler using CrewAI"""
    
    def __init__(self, api_key: str, model_name: str = "gemini-2.5-flash"):
        """Initialize with Gemini API configuration"""
        # Set the API key as environment variable
        os.environ['GOOGLE_API_KEY'] = api_key
        
        self.llm = LLM(
            model=f"gemini/{model_name}",
            api_key=api_key
        )
        
        # Create a single agent for financial SMS analysis
        self.financial_analyst = Agent(
            role="Expert Financial SMS Classifier",
            goal="Accurately distinguish between financial transaction SMS and non-financial SMS, then extract transaction details",
            backstory="""You are a highly experienced financial analyst with expertise in 
            Indian banking SMS patterns. You have analyzed millions of SMS messages and can 
            instantly recognize the difference between:
            1. Actual bank transaction notifications (debit/credit alerts, UPI confirmations, ATM withdrawals)
            2. Non-financial messages (restaurant recommendations, OTPs, promotional content, spam)
            
            You are extremely conservative in your classification - you only mark something as 
            financial if it contains clear evidence of a monetary transaction.""",
            llm=self.llm,
            verbose=False
        )
        
        # Define transaction categories
        self.categories = [
            'FOOD', 'SHOPPING', 'TRANSPORTATION', 'ENTERTAINMENT', 
            'UTILITIES', 'HEALTHCARE', 'EDUCATION', 'INVESTMENT',
            'SALARY', 'CASH', 'TRANSFER', 'BILLS', 'TRAVEL', 
            'GROCERY', 'INCOME', 'OTHERS'
        ]

    def create_batch_analysis_task(self, sms_batch: List[Dict[str, Any]]) -> Task:
        """Create analysis task for a batch of SMS messages"""
        
        # Format the batch for analysis
        sms_list = ""
        for i, sms in enumerate(sms_batch, 1):
            sms_list += f"""
SMS_{i}:
Sender: {sms['sender']}
Body: {sms['body']}
---"""
        
        task_description = f"""
        CRITICAL: Analyze these {len(sms_batch)} SMS messages and determine which represent ACTUAL financial transactions.
        
        {sms_list}
        
        CLASSIFICATION RULES:
        
        Mark as Financial=true ONLY if the SMS contains:
        ✅ Explicit transaction amounts (Rs.100, ₹500, $50)
        ✅ Account references (a/c XX1234, account ending 5678)
        ✅ Transaction verbs (debited, credited, withdrawn, paid, transferred)
        ✅ Banking/payment context (UPI, IMPS, NEFT, ATM, credit card)
        ✅ Transaction dates/times
        ✅ Balance information
        
        Mark as Financial=false for:
        ❌ Restaurant/store recommendations without transactions
        ❌ OTP messages
        ❌ Promotional/marketing content  
        ❌ Service notifications without monetary transactions
        ❌ General information messages
        ❌ Spam/unsolicited content
        ❌ Credit card offers/sales calls
        ❌ App download links
        
        For each SMS, if Financial=true, extract:
        - TYPE: "DEBIT" or "CREDIT" (based on transaction direction)
        - Account_last_4_digits: Last 4 digits mentioned (or null)
        - Category: One from {', '.join(self.categories)}
        - Confidence: 0.0-1.0 (how certain you are)
        - BALANCE_AFTER: Amount if mentioned (or null)
        
        If Financial=false, set all metadata fields to null.
        
        OUTPUT FORMAT (JSON array only, no other text):
        [
            {{
                "sms_number": 1,
                "Financial": true/false,
                "metadata": {{
                    "TYPE": "DEBIT/CREDIT or null",
                    "Account_last_4_digits": "XXXX or null", 
                    "Category": "category name or null",
                    "Confidence": 0.0-1.0,
                    "BALANCE_AFTER": "amount or null"
                }}
            }},
            {{
                "sms_number": 2,
                "Financial": true/false,
                "metadata": {{
                    "TYPE": "DEBIT/CREDIT or null",
                    "Account_last_4_digits": "XXXX or null", 
                    "Category": "category name or null",
                    "Confidence": 0.0-1.0,
                    "BALANCE_AFTER": "amount or null"
                }}
            }}
        ]
        """
        
        return Task(
            description=task_description,
            agent=self.financial_analyst,
            expected_output="JSON array with analysis results for each SMS"
        )

    def analyze_batch(self, sms_batch: List[Dict[str, Any]]) -> List[Dict[str, Any]]:
        """Analyze a batch of SMS messages"""
        try:
            # Create and execute batch task
            task = self.create_batch_analysis_task(sms_batch)
            crew = Crew(
                agents=[self.financial_analyst],
                tasks=[task],
                verbose=False
            )
            
            result = crew.kickoff()
            result_text = str(result).strip()
            
            # Extract JSON array from the result
            json_match = re.search(r'\[.*\]', result_text, re.DOTALL)
            if json_match:
                json_str = json_match.group()
                try:
                    parsed_results = json.loads(json_str)
                    
                    # Ensure we have results for all SMS in batch
                    if len(parsed_results) == len(sms_batch):
                        return parsed_results
                    else:
                        print(f"Warning: Expected {len(sms_batch)} results, got {len(parsed_results)}")
                        # Pad with fallback results if needed
                        while len(parsed_results) < len(sms_batch):
                            parsed_results.append(self._create_fallback_result_item(len(parsed_results) + 1))
                        return parsed_results
                        
                except json.JSONDecodeError as e:
                    print(f"Failed to parse batch JSON: {e}")
                    print(f"Raw result: {json_str[:500]}...")
                    return [self._create_fallback_result_item(i+1) for i in range(len(sms_batch))]
            else:
                print(f"No JSON array found in batch result: {result_text[:500]}...")
                return [self._create_fallback_result_item(i+1) for i in range(len(sms_batch))]
                
        except Exception as e:
            print(f"Error analyzing SMS batch: {e}")
            return [self._create_fallback_result_item(i+1) for i in range(len(sms_batch))]

    def _create_fallback_result_item(self, sms_number: int) -> Dict[str, Any]:
        """Create a fallback result item for failed analyses"""
        return {
            "sms_number": sms_number,
            "Financial": False,
            "metadata": {
                "TYPE": None,
                "Account_last_4_digits": None,
                "Category": None,
                "Confidence": 0.0,
                "BALANCE_AFTER": None
            }
        }

    def create_analysis_task(self, sms_body: str, sender: str) -> Task:
        """Create analysis task for a single SMS"""
        
        task_description = f"""
        CRITICAL: Analyze this SMS message and determine if it represents an ACTUAL financial transaction.
        
        SMS Sender: {sender}
        SMS Body: {sms_body}
        
        CLASSIFICATION RULES:
        
        Mark as Financial=true ONLY if the SMS contains:
        ✅ Explicit transaction amounts (Rs.100, ₹500, $50)
        ✅ Account references (a/c XX1234, account ending 5678)
        ✅ Transaction verbs (debited, credited, withdrawn, paid, transferred)
        ✅ Banking/payment context (UPI, IMPS, NEFT, ATM, credit card)
        ✅ Transaction dates/times
        ✅ Balance information
        
        Mark as Financial=false for:
        ❌ Restaurant/store recommendations without transactions
        ❌ OTP messages
        ❌ Promotional/marketing content  
        ❌ Service notifications without monetary transactions
        ❌ General information messages
        ❌ Spam/unsolicited content
        ❌ Credit card offers/sales calls
        ❌ App download links
        
        EXAMPLES:
        
        Financial=true:
        - "Your a/c XX1234 is debited for Rs.500.00 on 15-09-25 for UPI transaction"
        - "Rs.1000 credited to your SBI account XX5678"
        - "ATM withdrawal of Rs.2000 from card XX9876"
        - "UPI payment of Rs.150 to Amazon successful"
        
        Financial=false:
        - "Here are some pet friendly Italian restaurants with outdoor seating"
        - "CREDUPI DO NOT COPY FORWARD OR SHARE THIS MESSAGE"
        - "Calling for HDFC credit Card"
        - "Your OTP is 123456"
        - "Download our new app"
        
        If Financial=true, extract:
        - TYPE: "DEBIT" or "CREDIT" (based on transaction direction)
        - Account_last_4_digits: Last 4 digits mentioned (or null)
        - Category: One from {', '.join(self.categories)}
        - Confidence: 0.0-1.0 (how certain you are)
        - BALANCE_AFTER: Amount if mentioned (or null)
        
        If Financial=false, set all metadata fields to null.
        
        OUTPUT FORMAT (JSON only, no other text):
        {{
            "Financial": true/false,
            "metadata": {{
                "TYPE": "DEBIT/CREDIT or null",
                "Account_last_4_digits": "XXXX or null", 
                "Category": "category name or null",
                "Confidence": 0.0-1.0,
                "BALANCE_AFTER": "amount or null"
            }}
        }}
        """
        
        return Task(
            description=task_description,
            agent=self.financial_analyst,
            expected_output="Valid JSON object with conservative financial classification and metadata"
        )

    def analyze_sms(self, sms_body: str, sender: str) -> Dict[str, Any]:
        """Analyze a single SMS message"""
        try:
            # Create and execute task
            task = self.create_analysis_task(sms_body, sender)
            crew = Crew(
                agents=[self.financial_analyst],
                tasks=[task],
                verbose=False
            )
            
            result = crew.kickoff()
            
            # Parse the JSON result
            result_text = str(result).strip()
            
            # Extract JSON from the result if it contains extra text
            json_match = re.search(r'\{.*\}', result_text, re.DOTALL)
            if json_match:
                json_str = json_match.group()
                try:
                    parsed_result = json.loads(json_str)
                    return parsed_result
                except json.JSONDecodeError:
                    print(f"Failed to parse JSON: {json_str}")
                    return self._create_fallback_result()
            else:
                print(f"No JSON found in result: {result_text}")
                return self._create_fallback_result()
                
        except Exception as e:
            print(f"Error analyzing SMS: {e}")
            return self._create_fallback_result()

    def _create_fallback_result(self) -> Dict[str, Any]:
        """Create fallback result for failed analysis"""
        return {
            "Financial": False,
            "metadata": {
                "TYPE": None,
                "Account_last_4_digits": None,
                "Category": None,
                "Confidence": 0.0,
                "BALANCE_AFTER": None
            }
        }

    def process_csv(self, input_file: str, output_file: str, max_records: Optional[int] = None, batch_size: int = 10) -> None:
        """Process CSV file and generate labeled data using batch processing"""
        print(f"Loading SMS data from {input_file}...")
        
        # Read CSV file
        df = pd.read_csv(input_file)
        
        if max_records:
            df = df.head(max_records)
            print(f"Processing first {max_records} records for testing...")
        
        print(f"Found {len(df)} SMS records to process")
        print(f"Using batch size: {batch_size}")
        
        labeled_data = []
        processed_count = 0
        financial_count = 0
        
        # Process in batches
        for batch_start in range(0, len(df), batch_size):
            batch_end = min(batch_start + batch_size, len(df))
            batch_df = df.iloc[batch_start:batch_end]
            
            print(f"\nProcessing batch {batch_start//batch_size + 1}/{(len(df) + batch_size - 1)//batch_size}")
            print(f"Records {batch_start + 1}-{batch_end} of {len(df)}")
            
            # Prepare batch data
            batch_sms = []
            batch_original_data = []
            
            for index, row in batch_df.iterrows():
                sms_data = {
                    'sms_id': row['SMS_ID'],
                    'sender': str(row['SENDER']),
                    'body': str(row['SMS_BODY']),
                    'timestamp': row['SMS_TIMESTAMP']
                }
                batch_sms.append(sms_data)
                
                original_data = {
                    'parsed_amount': row.get('PARSED_AMOUNT', ''),
                    'parsed_transaction_type': row.get('PARSED_TRANSACTION_TYPE', ''),
                    'parsed_account_number': row.get('PARSED_ACCOUNT_NUMBER', ''),
                    'parsed_merchant': row.get('PARSED_MERCHANT', ''),
                    'parsed_bank_type': row.get('PARSED_BANK_TYPE', ''),
                    'parsed_confidence': row.get('PARSED_CONFIDENCE', ''),
                }
                batch_original_data.append(original_data)
            
            # Analyze batch
            print(f"  Analyzing {len(batch_sms)} SMS messages...")
            batch_results = self.analyze_batch(batch_sms)
            
            # Process results
            for i, (sms_data, original_data, analysis_result) in enumerate(zip(batch_sms, batch_original_data, batch_results)):
                labeled_record = {
                    'sms_id': sms_data['sms_id'],
                    'sender': sms_data['sender'],
                    'sms_body': sms_data['body'],
                    'timestamp': sms_data['timestamp'],
                    'original_data': original_data,
                    'llm_analysis': analysis_result.get('metadata', {})
                }
                
                # Update to match the new batch result format
                labeled_record['llm_analysis']['Financial'] = analysis_result.get('Financial', False)
                
                labeled_data.append(labeled_record)
                processed_count += 1
                
                if analysis_result.get('Financial', False):
                    financial_count += 1
                    metadata = analysis_result.get('metadata', {})
                    print(f"    SMS {i+1}: ✓ Financial - {metadata.get('TYPE', 'N/A')} - {metadata.get('Category', 'N/A')}")
                else:
                    print(f"    SMS {i+1}: ✗ Non-financial")
            
            # Save progress after each batch
            self._save_intermediate_results(labeled_data, output_file, processed_count)
        
        # Save final results
        print(f"\nProcessing complete!")
        print(f"Total SMS processed: {processed_count}")
        print(f"Financial SMS found: {financial_count}")
        print(f"Non-financial SMS: {processed_count - financial_count}")
        print(f"Financial ratio: {financial_count/processed_count*100:.1f}%")
        
        self._save_final_results(labeled_data, output_file)

    def _save_intermediate_results(self, data: List[Dict], output_file: str, count: int) -> None:
        """Save intermediate results"""
        temp_file = output_file.replace('.json', f'_temp_{count}.json')
        with open(temp_file, 'w', encoding='utf-8') as f:
            json.dump(data, f, indent=2, ensure_ascii=False)
        print(f"  Intermediate results saved to {temp_file}")

    def _save_final_results(self, data: List[Dict], output_file: str) -> None:
        """Save final results with metadata"""
        results = {
            'metadata': {
                'processed_at': datetime.now().isoformat(),
                'total_records': len(data),
                'financial_records': sum(1 for d in data if d['llm_analysis'].get('Financial', False)),
                'model_used': str(self.llm.model),
                'categories': self.categories
            },
            'records': data
        }
        
        with open(output_file, 'w', encoding='utf-8') as f:
            json.dump(results, f, indent=2, ensure_ascii=False)
        
        print(f"Final results saved to {output_file}")

    def analyze_sample(self, sms_body: str, sender: str) -> None:
        """Analyze a single SMS sample for testing"""
        print(f"Analyzing sample SMS...")
        print(f"Sender: {sender}")
        print(f"Body: {sms_body}")
        print("-" * 50)
        
        result = self.analyze_sms(sms_body, sender)
        
        print("Analysis Result:")
        print(json.dumps(result, indent=2))

def main():
    parser = argparse.ArgumentParser(description='SMS Financial Transaction Labeler using CrewAI and Gemini')
    parser.add_argument('--input', required=True, help='Input CSV file path')
    parser.add_argument('--output', required=True, help='Output JSON file path')
    parser.add_argument('--api-key', required=True, help='Google Gemini API key')
    parser.add_argument('--model', default='gemini-2.5-flash', help='Gemini model name (default: gemini-2.5-flash)')
    parser.add_argument('--max-records', type=int, help='Maximum records to process (for testing)')
    parser.add_argument('--batch-size', type=int, default=10, help='Batch size for processing (default: 10)')
    parser.add_argument('--sample', help='Analyze a single SMS sample (provide SMS body)')
    parser.add_argument('--sender', default='TEST', help='Sender for sample analysis')
    
    args = parser.parse_args()
    
    # Initialize labeler with API key
    labeler = SMSFinancialLabeler(api_key=args.api_key, model_name=args.model)
    
    if args.sample:
        # Analyze single sample
        labeler.analyze_sample(args.sample, args.sender)
    else:
        # Process CSV file with batch processing
        labeler.process_csv(args.input, args.output, args.max_records, args.batch_size)

if __name__ == '__main__':
    main()
