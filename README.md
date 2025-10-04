<div align="center">
  <img src="expense_tracker/assets/images/app_icon.png" alt="Personal Wallet Logo" width="120" height="120">
  
  # Personal Wallet 💰
  
  ### Your Smart, Privacy-First Money Manager
  
  [![Flutter](https://img.shields.io/badge/Flutter-3.9.0+-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
  [![License](https://img.shields.io/badge/License-MIT-green.svg?style=for-the-badge)](LICENSE)
  [![Material Design 3](https://img.shields.io/badge/Material%20Design-3-757575?style=for-the-badge&logo=material-design&logoColor=white)](https://m3.material.io/)
  
  **Know where your money goes. Make smarter financial decisions.**
  
  [What Can It Do?](#-what-can-it-do) • [See It In Action](#-see-it-in-action) • [Get Started](#-get-started) • [How To Use](#-how-to-use)
</div>

---

## 🌟 What Can It Do?

### 📊 **Your Money at a Glance**
- See exactly how much money you have across all your accounts
- View your recent spending and earnings in one place
- Beautiful charts that show if you're spending more than you earn
- Add new expenses or income with just one tap

### 💳 **Easy Expense Tracking**
- Add where you spent money or earned income in seconds
- Organize spending into categories like Food, Transport, Shopping, etc.
- Swipe left or right on any expense to edit or delete it
- Find any old transaction using the search bar
- Update multiple transactions at once to save time
- Works with multiple currencies (USD, EUR, INR, etc.)

### 🏦 **Manage All Your Money In One App**
- Add all your bank accounts, credit cards, and digital wallets
- Each account gets its own beautiful card showing current balance
- See how your account balance changes over time with charts
- Enter how much money was in the account when you started using the app
- View all accounts together to know your total wealth

### 📱 **Automatic Expense Detection** *(Special Feature!)*
- The app reads bank SMS messages and automatically finds your expenses
- Works with all major Indian banks (RBL, Axis, HDFC, ICICI, SBI, and more)
- Automatically figures out how much you spent and where
- You can review and confirm before it gets added to your records
- **100% Private**: Everything happens on your phone, no data sent anywhere
- Can be customized to work with any bank

### 📈 **Understand Your Spending**
- See colorful charts showing where your money goes (food, rent, entertainment, etc.)
- Track if you're spending more or less compared to last month
- Compare how much you earn vs how much you spend
- Beautiful circular charts that make understanding your finances fun
- Track money that friends owe you (reimbursements)
- Automatically spot when you move money between your own accounts

### 💾 **Your Data Stays With You**
- Everything is saved on your phone only - no internet required
- Export your data to Excel/CSV for backup or viewing on computer
- Import data from Excel/CSV files easily
- **Complete Privacy**: No account signup, no data collection, works completely offline
- Add labels to multiple transactions quickly
- Filter transactions by date, category, or amount

### 🎨 **Looks Great, Feels Great**
- Modern and clean design that's easy on the eyes
- App colors automatically match your phone's theme (Android 12+)
- Dark mode available for comfortable nighttime use
- Smooth animations make using the app enjoyable
- Phone vibrates gently when you tap buttons for better feedback
- Works perfectly on both phones and tablets

---

## 📸 See It In Action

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

## 🚀 Get Started

### For Regular Users (Just Want To Use The App)

**Coming Soon!** The app will be available on:
- Google Play Store (Android)
- Apple App Store (iOS)

For now, you can download the latest release from our [Releases Page](https://github.com/Devasy23/Personal-Wallet/releases).

### For Developers (Want To Build From Source)

**What You Need:**
- A computer with Flutter installed ([Download Flutter](https://flutter.dev/docs/get-started/install))
- Android Studio or VS Code
- An Android phone or emulator

**Steps:**

1. **Download the code**
   ```bash
   git clone https://github.com/Devasy23/Personal-Wallet.git
   cd Personal-Wallet/expense_tracker
   ```

2. **Install required packages**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

4. **Build an installable app**
   ```bash
   # For Android
   flutter build apk --release
   
   # The app will be created at: build/app/outputs/flutter-apk/app-release.apk
   ```

---

## 📖 How To Use

### First Time Setup

1. **Open the app** - You'll see a welcome screen
2. **Allow permissions** - The app needs storage permission to save your data
3. **Add your first account** - Go to the "Accounts" tab and tap the **+** button
   - Example: "HDFC Savings" with ₹10,000 starting balance
4. **Record your first expense** - Tap the **+** button and add an expense
   - Example: "Groceries" for ₹500

### Daily Use

#### ✏️ Recording What You Spend

1. Tap the **+ button** (big circular button at the bottom)
2. Fill in the details:
   - **What did you buy?** (e.g., "Coffee at Starbucks")
   - **How much did it cost?** (e.g., ₹250)
   - **What category?** (e.g., Food & Dining)
   - **Which account?** (e.g., HDFC Savings)
   - **Expense or Income?** (Toggle the switch)
3. Tap **Save** - Done!

#### 🏦 Adding Bank Accounts or Wallets

1. Go to **Accounts** tab (bottom navigation)
2. Tap the **+** button
3. Enter:
   - **Account name** (e.g., "Paytm Wallet" or "ICICI Credit Card")
   - **Starting balance** (how much money is in it now)
4. Tap **Save**

You can add as many accounts as you want - savings accounts, credit cards, cash, digital wallets, anything!

#### 📱 Let The App Read Your Bank SMS (Optional)

This is a cool feature that automatically finds your expenses from bank messages!

1. Go to **Settings** (gear icon)
2. Tap **SMS Settings**
3. Turn on **"Read bank SMS messages"**
4. Allow SMS permission when asked
5. Tap **"Review SMS Transactions"**
6. You'll see all detected expenses - tap to add them!

**How it works:** When your bank sends "You spent ₹500 at Amazon", the app reads it and creates an expense entry for you. Just review and confirm!

#### 📊 See Where Your Money Goes

1. Go to **Analytics** tab
2. You'll see colorful charts showing:
   - How much you spent on food, transport, shopping, etc.
   - Whether you spent more or less than you earned
   - How your spending changed over months
3. Tap on any chart to see more details

#### 💾 Backup Your Data

1. Open **Settings**
2. Tap **Export Data**
3. Choose where to save the file
4. Your data is saved as an Excel file (.csv)

To restore data later, use **Import Data** in Settings.

---

## 🎯 Tips & Tricks

### 💡 Make The Most Of Personal Wallet

✅ **Add transactions daily** - Spend 2 minutes each evening to record the day's expenses

✅ **Use categories** - It helps you see exactly where your money goes

✅ **Set up all accounts** - Add every account you use so you see your complete financial picture

✅ **Enable SMS reading** - Saves time! No need to manually enter bank transactions

✅ **Review weekly** - Check the Analytics tab once a week to spot spending patterns

✅ **Export monthly** - Back up your data once a month for safety

### ❓ Common Questions

**Q: Is my data safe?**  
A: Yes! Everything stays on your phone. No data is sent to any server or internet.

**Q: What if I change phones?**  
A: Export your data before switching. Then import it on your new phone.

**Q: Can I use it without internet?**  
A: Yes! The app works 100% offline.

**Q: Which banks are supported for SMS reading?**  
A: Most Indian banks (HDFC, ICICI, SBI, Axis, RBL, Kotak, and more). The app learns patterns automatically.

**Q: Is it free?**  
A: Yes, completely free and open-source. No ads, no hidden charges.

---

## 🛠️ Built With

This app is built using modern technology:

- **Flutter** - Makes the app work on both Android and iPhone
- **SQLite** - Stores your data securely on your phone
- **Material Design 3** - Google's latest design system for beautiful apps

<details>
<summary>📦 Complete Technical Details (Click to expand)</summary>

### Core Framework
- **[Flutter](https://flutter.dev)** - Cross-platform UI framework
- **[Dart](https://dart.dev)** - Programming language

### State Management
- **[Provider](https://pub.dev/packages/provider)** - Lightweight state management

### Database
- **[SQLite](https://pub.dev/packages/sqflite)** - Local database
- **[Path Provider](https://pub.dev/packages/path_provider)** - File system access

### UI & Design
- **[Material Design 3](https://m3.material.io/)** - Design system
- **[Dynamic Color](https://pub.dev/packages/dynamic_color)** - Material You theming
- **[FL Chart](https://pub.dev/packages/fl_chart)** - Charts and graphs
- **[Animations](https://pub.dev/packages/animations)** - Smooth transitions

### Features
- **[Flutter SMS Inbox](https://pub.dev/packages/flutter_sms_inbox)** - SMS reading
- **[Permission Handler](https://pub.dev/packages/permission_handler)** - Permission management
- **[File Picker](https://pub.dev/packages/file_picker)** - CSV import/export
- **[Shared Preferences](https://pub.dev/packages/shared_preferences)** - Settings storage
- **[UUID](https://pub.dev/packages/uuid)** - Unique identifiers

### Utilities
- **[CSV](https://pub.dev/packages/csv)** - CSV file handling
- **[Intl](https://pub.dev/packages/intl)** - Date and number formatting
- **[Logger](https://pub.dev/packages/logger)** - Development logging

</details>

---

## 🏗️ Project Structure

<details>
<summary>📁 For Developers: How The Code Is Organized (Click to expand)</summary>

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

</details>

---

## 🎯 What's Coming Next?

We're constantly working to make Personal Wallet better! Here's what's planned:

### 🚧 Coming Soon

- [ ] **Budget Alerts** - Set monthly spending limits and get notified when you're close
- [ ] **Repeat Transactions** - Automatically add rent, subscriptions, and regular bills
- [ ] **Custom Tags** - Add your own labels to organize transactions your way
- [ ] **PDF Reports** - Generate and share monthly expense reports
- [ ] **Bill Reminders** - Never forget a payment with smart notifications
- [ ] **Savings Goals** - Set targets and track your progress
- [ ] **Split Bills** - Track shared expenses with roommates or friends
- [ ] **Receipt Photos** - Take pictures of receipts and attach them
- [ ] **Home Screen Widget** - Check your balance without opening the app

### 💡 Ideas We're Exploring

- Family accounts with multiple users
- Web version for viewing on computer
- Voice commands - "Add ₹500 for groceries"
- Investment tracking for stocks and mutual funds
- Connection to bank accounts for automatic sync

---

## 🤝 Want To Help?

We'd love your help making Personal Wallet better!

### 🐛 Found A Problem?

If something doesn't work right, please [tell us about it](https://github.com/Devasy23/Personal-Wallet/issues). Include:
- What you were trying to do
- What went wrong
- Screenshots if possible
- Your phone model and Android version

### 💡 Have An Idea?

Got a feature request? [Share it with us](https://github.com/Devasy23/Personal-Wallet/issues)! Tell us:
- What feature you want
- How it would help you
- How you imagine it working

### 👨‍💻 Want To Contribute Code?

1. Fork the repository (make your own copy)
2. Create a branch for your feature
3. Make your changes
4. Test them thoroughly
5. Submit a pull request

We welcome all skill levels! Even fixing typos or improving documentation helps.

---

## � Get In Touch

**Developer:** Devasy - [@Devasy23](https://github.com/Devasy23)

**Project:** [https://github.com/Devasy23/Personal-Wallet](https://github.com/Devasy23/Personal-Wallet)

**Report Issues:** [GitHub Issues](https://github.com/Devasy23/Personal-Wallet/issues)

---

## 📜 License

This project is open-source and available under the MIT License. This means you can use it, modify it, and share it freely!

---

## 🙏 Thanks To

- Everyone who uses the app and provides feedback
- Contributors who help improve the code
- The Flutter team for creating an amazing framework
- All the open-source package developers

---

<div align="center">
  
  ### ⭐ Love Personal Wallet? Give us a star!
  
  Made with ❤️ and lots of ☕
  
  ![Privacy First](https://img.shields.io/badge/Privacy-First-green?style=flat-square&logo=shield)
  ![No Account Required](https://img.shields.io/badge/No%20Account-Required-blue?style=flat-square)
  ![100% Offline](https://img.shields.io/badge/100%25-Offline-orange?style=flat-square)
  ![Open Source](https://img.shields.io/badge/Open-Source-red?style=flat-square&logo=github)
  
  **Your money, your data, your control.**
  
</div>
