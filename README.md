<div align="center">
  <img src="expense_tracker/assets/images/app_icon.png" alt="Personal Wallet Logo" width="120" height="120">
  
  # Personal Wallet 💰
  
  ### Your Smart, Privacy-First Expense Tracker
  
  [![Flutter](https://img.shields.io/badge/Flutter-3.9.0+-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
  [![License](https://img.shields.io/badge/License-MIT-green.svg?style=for-the-badge)](LICENSE)
  [![Material Design 3](https://img.shields.io/badge/Material%20Design-3-757575?style=for-the-badge&logo=material-design&logoColor=white)](https://m3.material.io/)
  
  **Track expenses. Manage accounts. Stay in control.**
  
  [Features](#-features) • [Screenshots](#-screenshots) • [Installation](#-installation) • [Usage](#-usage) • [Tech Stack](#-tech-stack)
</div>

---

## 🌟 Features

### 📊 **Smart Dashboard**
- **Net Worth Overview**: See your financial health at a glance with real-time calculations
- **Recent Transactions**: Quick access to your latest financial activities
- **Monthly Insights**: Interactive charts showing income vs expenses trends
- **Quick Actions**: Add transactions instantly with floating action buttons

### 💳 **Transaction Management**
- **Intuitive Entry**: Add income and expenses with a clean, user-friendly interface
- **Smart Categorization**: Organize transactions with hierarchical categories
- **Swipe Actions**: Edit or delete transactions with smooth swipe gestures
- **Powerful Search**: Find any transaction quickly with advanced filtering
- **Bulk Operations**: Edit multiple transactions at once for efficiency
- **Multi-Currency Support**: Track expenses in different currencies with conversion rates

### 🏦 **Account Management**
- **Multiple Accounts**: Track unlimited bank accounts, wallets, and credit cards
- **Visual Cards**: Beautiful card-based interface for each account
- **Account Analytics**: Detailed balance trends and transaction history per account
- **Starting Balance**: Set initial balances when creating new accounts
- **Quick Overview**: See all your accounts and their balances in one place

### 📱 **SMS Auto-Import** *(Exclusive Feature)*
- **Automatic Parsing**: Extracts transaction data from bank SMS messages
- **Bank Support**: Pre-configured patterns for major banks (RBL, Axis, HDFC, ICICI, and more)
- **Smart Detection**: Identifies debit/credit, amount, merchant, and account info
- **Review & Approve**: Review parsed transactions before adding them
- **Privacy First**: All processing happens locally on your device
- **Customizable Patterns**: Add support for any bank with custom SMS patterns

### 📈 **Analytics & Insights**
- **Category Analysis**: Visualize spending patterns by category with interactive charts
- **Spending Trends**: Track how your expenses change over time
- **Income vs Expenses**: Compare your earnings and spending monthly
- **Sunburst Charts**: Beautiful hierarchical visualization of spending categories
- **Reimbursement Tracking**: Identify and mark reimbursement pairs automatically
- **Transfer Detection**: Automatically detect transfers between your accounts

### 💾 **Data Management**
- **Local Storage**: All data stored securely on your device using SQLite
- **Import/Export**: CSV import and export for backup and migration
- **Data Privacy**: No cloud sync, no tracking, 100% offline
- **Bulk Annotation**: Label multiple transactions efficiently
- **Search & Filter**: Advanced filtering by date, category, account, and amount

### 🎨 **Beautiful Design**
- **Material Design 3**: Modern, clean interface following Google's latest design guidelines
- **Material You**: Dynamic theming that adapts to your device's color scheme
- **Dark Mode**: Fully supported for comfortable nighttime use
- **Smooth Animations**: Polished transitions and micro-interactions
- **Haptic Feedback**: Tactile responses for better user experience
- **Responsive Layout**: Optimized for phones and tablets

---

## 📸 Screenshots

### Dashboard & Overview
<div align="center">
  
| Home Screen | Net Worth Display | Monthly Chart |
|------------|-------------------|---------------|
| ![Home Screen](.github/screenshots/home_screen.png) | ![Net Worth](.github/screenshots/net_worth.png) | ![Monthly Chart](.github/screenshots/monthly_chart.png) |
| Your financial command center | Real-time net worth tracking | Income vs expenses visualization |

</div>

### Transaction Management
<div align="center">
  
| Transaction List | Add Transaction | Swipe Actions |
|-----------------|-----------------|---------------|
| ![Transaction List](.github/screenshots/transaction_list.png) | ![Add Transaction](.github/screenshots/add_transaction.png) | ![Swipe Actions](.github/screenshots/swipe_actions.png) |
| All your transactions in one place | Quick and easy entry form | Edit or delete with gestures |

</div>

### Account Management
<div align="center">
  
| Accounts Overview | Account Details | Add Account |
|------------------|-----------------|-------------|
| ![Accounts](.github/screenshots/accounts.png) | ![Account Details](.github/screenshots/account_details.png) | ![Add Account](.github/screenshots/add_account.png) |
| Manage multiple accounts | Balance trends and history | Create new accounts |

</div>

### SMS Auto-Import
<div align="center">
  
| SMS Permissions | SMS Review | Parsed Transactions |
|----------------|------------|---------------------|
| ![SMS Permissions](.github/screenshots/sms_permissions.png) | ![SMS Review](.github/screenshots/sms_review.png) | ![Parsed Transactions](.github/screenshots/parsed_transactions.png) |
| Grant SMS access securely | Review detected transactions | Auto-extracted details |

</div>

### Analytics & Insights
<div align="center">
  
| Category Analysis | Spending Sunburst | Analytics Dashboard |
|------------------|-------------------|---------------------|
| ![Category Analysis](.github/screenshots/category_analysis.png) | ![Sunburst Chart](.github/screenshots/sunburst.png) | ![Analytics](.github/screenshots/analytics.png) |
| Spending by category | Interactive hierarchical view | Comprehensive insights |

</div>

### Settings & Customization
<div align="center">
  
| Settings Screen | Theme Options | SMS Settings |
|----------------|---------------|--------------|
| ![Settings](.github/screenshots/settings.png) | ![Themes](.github/screenshots/themes.png) | ![SMS Settings](.github/screenshots/sms_settings.png) |
| Customize your experience | Material You theming | Configure SMS parsing |

</div>

---

## 🚀 Installation

### Prerequisites
- Flutter SDK 3.9.0 or higher
- Dart SDK 3.9.0 or higher
- Android Studio / VS Code with Flutter extensions
- Android device or emulator (API level 21+) / iOS device

### Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/Devasy23/Personal-Wallet.git
   cd Personal-Wallet/expense_tracker
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

4. **Build for production**
   ```bash
   # For Android
   flutter build apk --release
   
   # For iOS
   flutter build ios --release
   ```

---

## 📖 Usage

### Getting Started

1. **First Launch**: Open the app and grant necessary permissions (storage for data, SMS for auto-import)
2. **Create an Account**: Navigate to the Accounts tab and add your first bank account or wallet
3. **Add Transactions**: Use the FAB (Floating Action Button) to add your first expense or income
4. **Enable SMS Import** *(Optional)*: Go to Settings → SMS Settings to enable automatic transaction detection from bank SMS

### Key Workflows

#### 📝 Adding a Transaction
1. Tap the **+** button on the Expense or Home screen
2. Fill in details:
   - **Description**: What was the transaction for?
   - **Amount**: How much?
   - **Category**: Select from predefined categories
   - **Account**: Which account to debit/credit
   - **Type**: Toggle between Debit (expense) and Credit (income)
   - **For Whom**: *(Optional)* Tag who it was for
3. Tap **Save**

#### 🏦 Managing Accounts
1. Go to **Accounts** tab
2. Tap **+** to add a new account
3. Enter account name and starting balance
4. Tap on any account card to view:
   - Balance trend chart
   - Recent transactions
   - Account-specific analytics

#### 📱 SMS Auto-Import
1. Navigate to **Settings** → **SMS Settings**
2. Enable **Parse SMS for Transactions**
3. Grant SMS permissions when prompted
4. Tap **Review SMS Transactions** to see parsed messages
5. Select transactions to import or edit details before adding

#### 📊 Viewing Analytics
1. Go to **Analytics** tab
2. Explore different views:
   - **Category Spending**: See where your money goes
   - **Monthly Trends**: Track spending patterns over time
   - **Income vs Expenses**: Compare earnings and spending
3. Tap on charts for detailed breakdowns

#### 💾 Import/Export Data
1. Open **Settings** → **Data Management**
2. **Export**: Save your data as CSV for backup
3. **Import**: Load transactions from CSV file
4. Use for backup, migration, or bulk data entry

---

## 🛠️ Tech Stack

### Core Framework
- **[Flutter](https://flutter.dev)** - Cross-platform UI framework
- **[Dart](https://dart.dev)** - Programming language

### State Management
- **[Provider](https://pub.dev/packages/provider)** - Lightweight and scalable state management

### Database
- **[SQLite](https://pub.dev/packages/sqflite)** - Local database for transaction storage
- **[Path Provider](https://pub.dev/packages/path_provider)** - File system path access

### UI & Design
- **[Material Design 3](https://m3.material.io/)** - Latest design system from Google
- **[Dynamic Color](https://pub.dev/packages/dynamic_color)** - Material You dynamic theming
- **[FL Chart](https://pub.dev/packages/fl_chart)** - Beautiful, animated charts
- **[Animations](https://pub.dev/packages/animations)** - Material motion animations

### Features
- **[Flutter SMS Inbox](https://pub.dev/packages/flutter_sms_inbox)** - Read SMS messages for auto-import
- **[Permission Handler](https://pub.dev/packages/permission_handler)** - Handle runtime permissions
- **[File Picker](https://pub.dev/packages/file_picker)** - Import/export CSV files
- **[Shared Preferences](https://pub.dev/packages/shared_preferences)** - Store app settings
- **[UUID](https://pub.dev/packages/uuid)** - Generate unique transaction IDs

### Data Handling
- **[CSV](https://pub.dev/packages/csv)** - Parse and generate CSV files
- **[Intl](https://pub.dev/packages/intl)** - Internationalization and date formatting
- **[Logger](https://pub.dev/packages/logger)** - Beautiful console logging

### Development Tools
- **[Flutter Lints](https://pub.dev/packages/flutter_lints)** - Official linting rules
- **[Flutter Launcher Icons](https://pub.dev/packages/flutter_launcher_icons)** - Generate app icons

---

## 🏗️ Project Structure

```
expense_tracker/
├── lib/
│   ├── main.dart                    # App entry point
│   ├── core/                        # Core functionality
│   │   └── animations/              # Custom animation definitions
│   ├── models/                      # Data models
│   │   ├── transaction.dart         # Transaction model
│   │   ├── account.dart             # Account model
│   │   ├── category.dart            # Category model
│   │   ├── parsed_transaction.dart  # SMS parsed transaction
│   │   ├── bank_sms_pattern.dart    # Bank SMS pattern model
│   │   └── ...
│   ├── screens/                     # UI Screens
│   │   ├── home_screen.dart         # Dashboard
│   │   ├── expense_screen.dart      # Transaction list
│   │   ├── accounts_screen.dart     # Account management
│   │   ├── analytics_screen.dart    # Analytics & charts
│   │   ├── settings_screen.dart     # App settings
│   │   ├── sms_review_screen.dart   # SMS transaction review
│   │   └── ...
│   ├── providers/                   # State management
│   │   ├── transaction_provider.dart
│   │   ├── account_provider.dart
│   │   ├── settings_provider.dart
│   │   └── currency_provider.dart
│   ├── services/                    # Business logic
│   │   ├── database_service.dart    # SQLite operations
│   │   ├── sms_service.dart         # SMS processing
│   │   ├── sms_parser_service.dart  # SMS pattern matching
│   │   ├── csv_import_service.dart  # CSV import logic
│   │   ├── csv_export_service.dart  # CSV export logic
│   │   └── ...
│   ├── widgets/                     # Reusable UI components
│   └── utils/                       # Helper functions
├── assets/                          # Images, fonts, etc.
├── android/                         # Android platform code
├── ios/                            # iOS platform code
└── pubspec.yaml                    # Project dependencies
```

---

## 🎯 Roadmap

### 🚧 Planned Features

- [ ] **Budget Management**: Set monthly budgets per category with alerts
- [ ] **Recurring Transactions**: Automate regular expenses and income
- [ ] **Tags & Labels**: Add custom tags to transactions for better organization
- [ ] **Advanced Reports**: Generate PDF reports with detailed analytics
- [ ] **Cloud Backup** *(Optional)*: Encrypted cloud sync for multi-device access
- [ ] **Bill Reminders**: Never miss a payment with smart notifications
- [ ] **Goal Tracking**: Set and track savings goals
- [ ] **Split Expenses**: Track shared expenses with friends and family
- [ ] **Receipt Scanner**: OCR-based receipt scanning and attachment
- [ ] **Widgets**: Home screen widgets for quick access to data
- [ ] **Investment Tracking**: Monitor stocks, mutual funds, and other investments

### 💡 Under Consideration

- Multi-user support for families
- Web dashboard
- Bank API integration for automatic sync
- AI-powered spending insights
- Voice-based transaction entry

---

## 🤝 Contributing

Contributions are welcome! Here's how you can help:

1. **Fork the repository**
2. **Create a feature branch** (`git checkout -b feature/AmazingFeature`)
3. **Commit your changes** (`git commit -m 'Add some AmazingFeature'`)
4. **Push to the branch** (`git push origin feature/AmazingFeature`)
5. **Open a Pull Request**

Please ensure your code follows the existing style and includes appropriate tests.

### Development Guidelines

- Follow Flutter/Dart best practices
- Use meaningful commit messages
- Add comments for complex logic
- Update documentation when adding features
- Test on both Android and iOS if possible

---

## 🐛 Bug Reports & Feature Requests

Found a bug or have a feature request? Please [open an issue](https://github.com/Devasy23/Personal-Wallet/issues) with:

- **Bug Reports**: Steps to reproduce, expected vs actual behavior, screenshots
- **Feature Requests**: Clear description, use cases, mockups if applicable

---

## 📜 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 🙏 Acknowledgments

- **Flutter Team** for the amazing framework
- **Material Design Team** for design guidelines
- **Open Source Community** for incredible packages
- All contributors who help improve this project

---

## 📞 Contact

**Devasy** - [@Devasy23](https://github.com/Devasy23)

Project Link: [https://github.com/Devasy23/Personal-Wallet](https://github.com/Devasy23/Personal-Wallet)

---

<div align="center">
  
  ### ⭐ Star this repo if you find it helpful!
  
  Made with ❤️ using Flutter
  
  ![Flutter](https://img.shields.io/badge/Made%20with-Flutter-02569B?style=flat-square&logo=flutter)
  ![Privacy First](https://img.shields.io/badge/Privacy-First-green?style=flat-square&logo=shield)
  ![Open Source](https://img.shields.io/badge/Open-Source-orange?style=flat-square&logo=github)
  
</div>
