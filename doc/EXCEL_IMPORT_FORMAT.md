# Excel Import Format Guide

## Overview

The Excel import feature allows you to import transactions directly by specifying which user each transaction belongs to using a "User Email" column.

## Required Excel Format

Your Excel file should have the following columns (headers can be in any order):

### Required Columns

1. **Date** - Transaction date
   - Formats supported: "2024-11-01", "Nov-2024", "1-Nov-2024", Excel date numbers
   - Example: `2024-11-01` or `Nov-2024`

2. **Income** - Income amount (leave empty if not applicable)
   - Example: `50000` or `50000.50`

3. **Expense** - Expense amount (leave empty if not applicable)
   - Example: `5000` or `5000.25`

4. **User Email** - Email address of the user who owns this transaction
   - Must match exactly with a user email in the system
   - Example: `user@example.com` or `rehan@ledgit.com`

### Optional Columns

5. **Description** - Transaction description
   - Example: `Salary payment` or `Groceries`

## Example Excel Format

| Date       | Income | Expense | Description        | User Email          |
|------------|--------|---------|--------------------|---------------------|
| 2024-11-01 | 50000  |         | Salary             | user@example.com    |
| 2024-11-02 |        | 5000    | Groceries          | user@example.com    |
| 2024-11-03 | 30000  |         | Freelance Payment  | admin@ledgit.com   |
| 2024-11-04 |        | 2000    | Utilities          | admin@ledgit.com   |

## Column Header Variations

The system automatically detects columns by looking for these keywords in headers:

- **Date**: "date", "Date", "DATE"
- **Income**: "income", "Income", "INCOME"
- **Expense**: "expense", "Expense", "EXPENSE"
- **User Email**: "user email", "User Email", "email", "Email", "user_email"
- **Description**: "description", "Description", "DESCRIPTION", "desc", "Desc"

## Important Notes

1. **User Email Must Exist**: The email in the "User Email" column must exactly match a user email in the system. If not found, that transaction will be skipped with a warning.

2. **At Least One Amount Required**: Each row must have either an Income or Expense amount (or both).

3. **Date Format**: The system supports multiple date formats, but ISO format (YYYY-MM-DD) is recommended.

4. **Column Order**: Columns can be in any order - the system automatically detects them by header names.

5. **Empty Cells**: Empty cells are allowed for Income or Expense (but at least one must have a value).

## How to Prepare Your Excel File

1. Open your Excel file
2. Ensure you have a header row with column names
3. Add a "User Email" column if it doesn't exist
4. Fill in the user email for each transaction row
5. Make sure all user emails match existing users in the system
6. Save the file as .xlsx or .csv format
7. Upload via the "Import Excel" feature

## Migration from Old Format

If you have the old format with person-wise totals (columns K-N), you can:

1. Add a new "User Email" column to your transaction data
2. Manually assign each transaction to a user by filling in their email
3. Remove or ignore the person-wise totals section (it's no longer needed)

## Troubleshooting

- **"User not found" errors**: Check that the email in your Excel matches exactly with user emails in the system (case-insensitive, but must match otherwise)
- **"No transactions found"**: Ensure your file has a header row and at least one data row with valid dates and amounts
- **Date parsing errors**: Try using ISO format (YYYY-MM-DD) for dates

