# Ledgit - Simple Ledger Management System

A clean and simple web-based ledger management system built with Ruby on Rails 8.1, designed for personal financial tracking.

## 🚀 Quick Start

### Prerequisites

- Ruby 3.4.4+
- PostgreSQL 12+
- Node.js 18+ (for TailwindCSS)
- Bundler

### Installation

```bash
# 1. Install dependencies
bundle install

# 2. Set up database
rails db:create db:migrate db:seed

# 3. Start the application
bin/dev
```

Visit http://localhost:3000

**Default Credentials:**
- Admin: `admin@ledgit.com` / `password123`
- User: `user@ledgit.com` / `password123`

## ✨ Features

### Core Functionality
- ✅ **User Authentication** - Sign up and login
- ✅ **Transaction Management** - Record 4 types of transactions:
  - **Income** - Money received
  - **Expense** - Money spent
  - **Loan Taken** - Loans received
  - **Loan Returned** - Loans repaid
- ✅ **Automatic Balance Calculation** - Running balance computed automatically
- ✅ **Financial Reports** - View totals for:
  - Total Income
  - Total Expense
  - Net Loan (Taken - Returned)
  - Current Holding (Income - Expense - Net Loan)
- ✅ **Monthly Reports** - Monthly breakdowns with charts
- ✅ **CSV Import/Export** - Import and export transactions
- ✅ **PDF Reports** - Generate formatted PDF reports
- ✅ **Dark Mode** - Toggle between light and dark themes
- ✅ **Responsive Design** - Works on all devices

## 🗄️ Database Schema

### Simple Structure

```
Users (authentication)
  └─ Transactions (4 types)
      └─ Running Balance (auto-calculated)
```

**Tables:**
- `users` - User accounts (authentication)
- `transactions` - Financial transactions with 4 types

See [DEVELOPMENT.md](./DEVELOPMENT.md#database-schema--erd) for detailed ERD.

## 🛠️ Tech Stack

- **Backend:** Ruby on Rails 8.1.1
- **Database:** PostgreSQL
- **Frontend:** TailwindCSS, Hotwire (Turbo + Stimulus)
- **Charts:** Chartkick
- **Authentication:** Devise
- **PDF:** Prawn

## 📖 Documentation

- [DEVELOPMENT.md](./DEVELOPMENT.md) - Complete development documentation
- [SIMPLIFICATION_SUMMARY.md](./SIMPLIFICATION_SUMMARY.md) - What was simplified

## 🎯 How It Works

1. **Sign Up / Login** - Create an account or login
2. **Record Transactions** - Add income, expense, loan taken, or loan returned
3. **View Dashboard** - See totals and recent transactions
4. **Generate Reports** - View monthly summaries and export data

## 📝 License

Proprietary - All rights reserved

---

For detailed documentation, architecture, and development guidelines, please refer to [DEVELOPMENT.md](./DEVELOPMENT.md).
