# Ledgit - Simple Ledger Management System

## 📋 Table of Contents

1. [Project Overview](#project-overview)
2. [Database Schema & ERD](#database-schema--erd)
3. [System Architecture](#system-architecture)
4. [Setup Instructions](#setup-instructions)
5. [Features](#features)
6. [API & Routes](#api--routes)
7. [Models & Business Logic](#models--business-logic)
8. [Development Guidelines](#development-guidelines)
9. [Testing](#testing)
10. [Deployment](#deployment)

---

## 🎯 Project Overview

**Ledgit** is a simple and clean web-based ledger management system built with Ruby on Rails 8.1. It provides an easy solution for personal financial tracking with automatic balance calculations and comprehensive reporting.

### Key Capabilities

- ✅ User authentication (sign up/login)
- ✅ Transaction recording with 4 types (Income, Expense, Loan Taken, Loan Returned)
- ✅ Automatic running balance calculation
- ✅ Monthly financial summaries
- ✅ Loan tracking (taken vs returned)
- ✅ Current holdings calculation
- ✅ CSV import/export
- ✅ PDF report generation
- ✅ Interactive charts and visualizations
- ✅ Dark mode support
- ✅ Multi-user authentication

---

## 🗄️ Database Schema & ERD

### Entity Relationship Diagram

```mermaid
erDiagram
    USERS ||--o{ TRANSACTIONS : creates
    USERS {
        bigint id PK
        string email UK
        string encrypted_password
        string name
        string role
        datetime remember_created_at
        datetime created_at
        datetime updated_at
    }
    TRANSACTIONS {
        bigint id PK
        bigint user_id FK
        date date
        string transaction_type "income|expense|loan_taken|loan_returned"
        decimal amount "precision:12, scale:2"
        text description
        decimal running_balance "precision:12, scale:2"
        datetime created_at
        datetime updated_at
    }
```

### Database Tables

#### `users` Table

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | bigint | PRIMARY KEY | Auto-increment ID |
| `email` | string | UNIQUE, NOT NULL | User email address |
| `encrypted_password` | string | NOT NULL | Devise encrypted password |
| `name` | string | NOT NULL | User full name |
| `role` | string | DEFAULT 'user' | User role (admin/user) |
| `remember_created_at` | datetime | NULLABLE | Remember me token timestamp |
| `created_at` | datetime | NOT NULL | Record creation timestamp |
| `updated_at` | datetime | NOT NULL | Record update timestamp |

**Indexes:**
- `index_users_on_email` (UNIQUE)

#### `transactions` Table

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | bigint | PRIMARY KEY | Auto-increment ID |
| `user_id` | bigint | FOREIGN KEY, NOT NULL | Owner of the transaction |
| `date` | date | NOT NULL | Transaction date |
| `transaction_type` | string | NOT NULL | One of: 'income', 'expense', 'loan_taken', 'loan_returned' |
| `amount` | decimal(12,2) | NOT NULL | Transaction amount |
| `description` | text | NULLABLE | Transaction description |
| `running_balance` | decimal(12,2) | NOT NULL | Calculated running balance |
| `created_at` | datetime | NOT NULL | Record creation timestamp |
| `updated_at` | datetime | NOT NULL | Record update timestamp |

**Indexes:**
- `index_transactions_on_user_id`
- `index_transactions_on_date`
- `index_transactions_on_transaction_type`
- `index_transactions_on_date_and_transaction_type`

**Foreign Keys:**
- `fk_rails_...` → `users(id)` ON DELETE CASCADE

### Relationships

1. **User → Transactions** (One-to-Many)
   - A user can have many transactions
   - Transactions are user-scoped
   - Each transaction belongs to exactly one user

### Transaction Types

The system supports 4 transaction types:

1. **income** - Money received (increases balance)
2. **expense** - Money spent (decreases balance)
3. **loan_taken** - Loan received (increases balance)
4. **loan_returned** - Loan repaid (decreases balance)

---

## 🏗️ System Architecture

### MVC Architecture

```
┌─────────────────────────────────────────────────────────┐
│                      Presentation Layer                  │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │   Views       │  │  Helpers     │  │  JavaScript   │  │
│  │  (ERB +       │  │  (Helpers)   │  │  (Stimulus)  │  │
│  │  TailwindCSS) │  │              │  │              │  │
│  └──────────────┘  └──────────────┘  └──────────────┘  │
└─────────────────────────────────────────────────────────┘
                          ↕
┌─────────────────────────────────────────────────────────┐
│                    Controller Layer                       │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │  Dashboard   │  │ Transactions  │  │   Reports    │  │
│  │  Controller  │  │  Controller   │  │  Controller │  │
│  └──────────────┘  └──────────────┘  └──────────────┘  │
└─────────────────────────────────────────────────────────┘
                          ↕
┌─────────────────────────────────────────────────────────┐
│                      Model Layer                          │
│  ┌──────────────┐  ┌──────────────┐                     │
│  │     User     │  │ Transaction  │                     │
│  │   (Devise)   │  │  (Business   │                     │
│  │              │  │   Logic)     │                     │
│  └──────────────┘  └──────────────┘                     │
└─────────────────────────────────────────────────────────┘
                          ↕
┌─────────────────────────────────────────────────────────┐
│                    Database Layer                         │
│              PostgreSQL Database                          │
│  ┌──────────┐  ┌──────────┐                              │
│  │  users   │  │transactions│                            │
│  └──────────┘  └──────────┘                              │
└─────────────────────────────────────────────────────────┘
```

### Technology Stack

- **Backend:** Ruby on Rails 8.1.1
- **Database:** PostgreSQL
- **Frontend:** 
  - TailwindCSS 2.0+ (Styling)
  - Hotwire (Turbo + Stimulus)
  - Chartkick (Charts)
- **Authentication:** Devise
- **PDF Generation:** Prawn
- **Pagination:** Kaminari

---

## 🚀 Setup Instructions

### Prerequisites

- Ruby 3.4.4 or higher
- PostgreSQL 12+ (installed and running)
- Node.js 18+ (for TailwindCSS)
- Bundler gem

### Step 1: Clone and Install Dependencies

```bash
# Navigate to project directory
cd /home/dev/dev/ledgit

# Install Ruby dependencies
bundle install
```

### Step 2: Database Setup

```bash
# Create PostgreSQL databases
createdb ledgit_development
createdb ledgit_test

# Or set environment variables
export DATABASE_USERNAME=postgres
export DATABASE_PASSWORD=your_password
export DATABASE_HOST=localhost

# Run migrations
rails db:migrate

# Seed the database with sample data
rails db:seed
```

### Step 3: Start the Application

```bash
# Start Rails server and TailwindCSS watcher
bin/dev

# Or separately:
# Terminal 1: Rails server
rails server

# Terminal 2: TailwindCSS watcher
rails tailwindcss:watch
```

### Step 4: Access the Application

- **URL:** http://localhost:3000
- **Admin Login:**
  - Email: `admin@ledgit.com`
  - Password: `password123`
- **User Login:**
  - Email: `user@ledgit.com`
  - Password: `password123`

---

## ✨ Features

### 1. User Authentication

- **Sign Up:** Create new user accounts
- **Login/Logout:** Secure authentication with Devise
- **Role-based Access:** Admin and User roles
- **Remember Me:** Persistent login sessions

### 2. Transaction Management

- **Create Transactions:** Add transactions with 4 types:
  - Income
  - Expense
  - Loan Taken
  - Loan Returned
- **Edit/Delete:** Modify or remove existing transactions
- **Automatic Balance Calculation:** Running balance computed automatically
- **Filtering:** Filter by type, date range, and search
- **Pagination:** Efficient handling of large transaction lists

### 3. Dashboard

- **Summary Cards:** 
  - Total Income
  - Total Expense
  - Net Loan (Taken - Returned)
  - Current Holding (Income - Expense - Net Loan)
- **Charts:** 
  - Monthly income vs expense (line chart)
  - Monthly loans (column chart)
- **Recent Transactions:** Last 10 transactions

### 4. Reports

- **Financial Summary:**
  - Total Income
  - Total Expense
  - Loan Taken
  - Loan Returned
  - Net Loan
  - Current Holding
- **Monthly Reports:**
  - Monthly income/expense breakdown
  - Monthly loan breakdown
  - Closing balance per month
  - Year-wise filtering
  - Visual charts
- **Export Options:**
  - CSV export
  - PDF generation

### 5. Data Import/Export

- **CSV Import:** Bulk import transactions from CSV
- **CSV Export:** Export all transactions to CSV
- **PDF Export:** Generate formatted PDF reports

### 6. User Experience

- **Dark Mode:** Toggle between light and dark themes
- **Responsive Design:** Mobile-friendly interface
- **Search & Filter:** Advanced filtering options
- **Flash Messages:** User-friendly notifications

---

## 🔌 API & Routes

### Routes Overview

```ruby
# Authentication (Devise)
devise_for :users

# Dashboard
GET  /dashboard          # Dashboard index

# Transactions
GET  /transactions       # List all transactions
GET  /transactions/new   # New transaction form
POST /transactions       # Create transaction
GET  /transactions/:id  # Show transaction
GET  /transactions/:id/edit  # Edit form
PATCH/PUT /transactions/:id  # Update transaction
DELETE /transactions/:id     # Delete transaction
GET  /transactions/import    # Import form
POST /transactions/upload   # Process CSV upload
GET  /transactions/export   # Export CSV

# Reports
GET  /reports            # Reports index
GET  /reports/export_csv # Export CSV
GET  /reports/export_pdf # Export PDF
```

### Controller Actions

#### DashboardController

```ruby
# GET /dashboard
def index
  # Returns:
  # - @transactions (recent 10)
  # - @total_income
  # - @total_expense
  # - @total_loan_taken
  # - @total_loan_returned
  # - @net_loan
  # - @current_holding
  # - @monthly_income (for charts)
  # - @monthly_expense (for charts)
  # - @monthly_loan_taken (for charts)
  # - @monthly_loan_returned (for charts)
end
```

#### TransactionsController

```ruby
# GET /transactions
def index
  # Supports filters:
  # - type (income/expense/loan_taken/loan_returned)
  # - start_date, end_date
  # - search (description/amount)
  # Returns paginated @transactions
end

# POST /transactions
def create
  # Creates transaction
  # Automatically calculates running_balance
  # Validates transaction_type is one of 4 types
end
```

#### ReportsController

```ruby
# GET /reports?year=2024
def index
  # Returns:
  # - @year
  # - @total_income
  # - @total_expense
  # - @total_loan_taken
  # - @total_loan_returned
  # - @net_loan
  # - @current_holding
  # - @monthly_totals (hash with month data)
  # - @monthly_income_chart
  # - @monthly_expense_chart
  # - @monthly_loan_chart
end
```

---

## 📊 Models & Business Logic

### User Model

```ruby
class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  
  has_many :transactions, dependent: :destroy
  
  validates :name, presence: true
  validates :role, inclusion: { in: %w[admin user] }
  
  def admin?
    role == 'admin'
  end
end
```

### Transaction Model

**Key Methods:**

```ruby
# Automatic running balance calculation
before_validation :calculate_running_balance, on: :create

# Calculate running balance
def calculate_running_balance
  # Gets previous balance from same user
  # Adds/subtracts based on transaction type:
  # - income: +amount
  # - expense: -amount
  # - loan_taken: +amount
  # - loan_returned: -amount
  # Sets running_balance
end

# Recalculate all balances (for data integrity)
Transaction.recalculate_all_balances!

# CSV Import/Export
Transaction.to_csv(transactions)
Transaction.import_from_csv(file, user)
```

**Scopes:**

```ruby
scope :income, -> { where(transaction_type: 'income') }
scope :expense, -> { where(transaction_type: 'expense') }
scope :loan_taken, -> { where(transaction_type: 'loan_taken') }
scope :loan_returned, -> { where(transaction_type: 'loan_returned') }
scope :by_date_range, ->(start, end) { where(date: start..end) }
scope :recent, -> { order(date: :desc, created_at: :desc) }
```

**Validations:**

```ruby
validates :date, presence: true
validates :transaction_type, presence: true, 
          inclusion: { in: %w[income expense loan_taken loan_returned] }
validates :amount, presence: true, numericality: { greater_than: 0 }
validates :running_balance, presence: true
```

### Financial Calculations

**Current Holding Formula:**
```
Current Holding = Total Income - Total Expense - Net Loan
Net Loan = Total Loan Taken - Total Loan Returned
```

**Running Balance:**
- Calculated automatically for each transaction
- Based on previous transactions of the same user
- Updated when transactions are created, updated, or deleted

---

## 📝 Development Guidelines

### Code Style

- Follow Rails conventions
- Use RuboCop for linting
- Write descriptive method names
- Add comments for complex logic

### Database Migrations

```bash
# Create migration
rails generate migration AddColumnToTable column:type

# Run migrations
rails db:migrate

# Rollback
rails db:rollback
```

### Adding New Features

1. Generate model/controller/views using Rails generators
2. Add routes to `config/routes.rb`
3. Write business logic in models
4. Create views with TailwindCSS
5. Test thoroughly
6. Update documentation

### Running Tests

```bash
# Run all tests
rails test

# Run specific test file
rails test test/models/transaction_test.rb

# Run with coverage
COVERAGE=true rails test
```

### Debugging

```bash
# Rails console
rails console

# Check logs
tail -f log/development.log

# Debug with byebug
# Add 'byebug' in code to pause execution
```

---

## 🧪 Testing

### Test Structure

```
test/
├── models/
│   ├── transaction_test.rb
│   └── user_test.rb
├── controllers/
│   ├── transactions_controller_test.rb
│   ├── dashboard_controller_test.rb
│   └── reports_controller_test.rb
└── fixtures/
    ├── transactions.yml
    └── users.yml
```

### Sample Test

```ruby
# test/models/transaction_test.rb
require "test_helper"

class TransactionTest < ActiveSupport::TestCase
  test "calculates running balance correctly for income" do
    user = users(:one)
    transaction = user.transactions.create!(
      date: Date.today,
      transaction_type: 'income',
      amount: 1000.0,
      description: 'Test'
    )
    assert_equal 1000.0, transaction.running_balance
  end
  
  test "validates transaction type" do
    user = users(:one)
    transaction = user.transactions.build(
      date: Date.today,
      transaction_type: 'invalid',
      amount: 1000.0
    )
    assert_not transaction.valid?
  end
end
```

---

## 🚢 Deployment

### Production Checklist

- [ ] Set `RAILS_ENV=production`
- [ ] Set `SECRET_KEY_BASE`
- [ ] Configure PostgreSQL connection
- [ ] Set up SSL certificate
- [ ] Configure email (for Devise)
- [ ] Set up background jobs (if needed)
- [ ] Configure asset compilation
- [ ] Set up monitoring/logging

### Environment Variables

```bash
DATABASE_USERNAME=postgres
DATABASE_PASSWORD=secure_password
DATABASE_HOST=localhost
RAILS_ENV=production
SECRET_KEY_BASE=your_secret_key
```

### Docker Deployment

```bash
# Build image
docker build -t ledgit .

# Run container
docker run -p 3000:3000 \
  -e DATABASE_USERNAME=postgres \
  -e DATABASE_PASSWORD=password \
  ledgit
```

---

## 📚 Additional Resources

### Documentation Links

- [Rails Guides](https://guides.rubyonrails.org/)
- [Devise Documentation](https://github.com/heartcombo/devise)
- [TailwindCSS Documentation](https://tailwindcss.com/docs)
- [Chartkick Documentation](https://chartkick.com/)

### Project Structure

```
ledgit/
├── app/
│   ├── controllers/      # Controllers
│   ├── models/           # Models
│   ├── views/            # ERB templates
│   ├── helpers/          # View helpers
│   ├── assets/           # CSS/JS
│   └── pdfs/             # PDF generators
├── config/               # Configuration
├── db/                   # Migrations & seeds
├── test/                 # Tests
└── public/               # Static files
```

---

## 🎯 Key Features Explained

### Transaction Types

1. **Income** - Money you receive
   - Examples: Salary, Freelance work, Investment returns
   - Effect: Increases your balance

2. **Expense** - Money you spend
   - Examples: Rent, Groceries, Utilities
   - Effect: Decreases your balance

3. **Loan Taken** - Loans you receive
   - Examples: Personal loan, Money borrowed from friend
   - Effect: Increases your balance (you have more money)

4. **Loan Returned** - Loans you repay
   - Examples: Loan repayment, Returning borrowed money
   - Effect: Decreases your balance (you pay back)

### Financial Metrics

- **Total Income:** Sum of all income transactions
- **Total Expense:** Sum of all expense transactions
- **Net Loan:** Loan Taken - Loan Returned
- **Current Holding:** Income - Expense - Net Loan

This represents your actual available money after accounting for all transactions and loans.

---

## 🤝 Contributing

1. Create a feature branch
2. Make your changes
3. Write/update tests
4. Submit a pull request

---

## 📄 License

This project is proprietary software. All rights reserved.

---

## 👥 Support

For issues or questions, please contact the development team.

---

**Last Updated:** December 2024
**Version:** 2.0.0 (Simplified)
**System Type:** Simple Personal Ledger Management
