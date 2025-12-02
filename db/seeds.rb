# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "🌱 Seeding database..."

# Create admin user
admin = User.find_or_create_by!(email: "admin@ledgit.com") do |user|
  user.name = "Admin User"
  user.password = "password123"
  user.password_confirmation = "password123"
  user.role = "admin"
end
puts "✅ Created admin user: #{admin.email}"

# Create regular user
user = User.find_or_create_by!(email: "user@ledgit.com") do |u|
  u.name = "Test User"
  u.password = "password123"
  u.password_confirmation = "password123"
  u.role = "user"
end
puts "✅ Created test user: #{user.email}"

# Create sample transactions for the admin user
if admin.transactions.count == 0
  base_date = Date.today - 30.days
  
  transactions_data = [
    { date: base_date + 1.day, type: "income", amount: 50000.0, description: "Salary" },
    { date: base_date + 2.days, type: "expense", amount: 5000.0, description: "Rent" },
    { date: base_date + 3.days, type: "expense", amount: 2000.0, description: "Groceries" },
    { date: base_date + 5.days, type: "income", amount: 10000.0, description: "Freelance work" },
    { date: base_date + 7.days, type: "expense", amount: 1500.0, description: "Utilities" },
    { date: base_date + 10.days, type: "loan_taken", amount: 3000.0, description: "Loan from friend" },
    { date: base_date + 12.days, type: "income", amount: 5000.0, description: "Investment return" },
    { date: base_date + 15.days, type: "expense", amount: 2500.0, description: "Shopping" },
    { date: base_date + 18.days, type: "loan_returned", amount: 1000.0, description: "Partial loan repayment" },
    { date: base_date + 20.days, type: "expense", amount: 1000.0, description: "Transportation" },
    { date: base_date + 22.days, type: "expense", amount: 2000.0, description: "Dining out" },
    { date: base_date + 25.days, type: "income", amount: 12000.0, description: "Bonus" },
    { date: base_date + 28.days, type: "expense", amount: 4000.0, description: "Medical expenses" }
  ]
  
  transactions_data.each do |t_data|
    transaction = admin.transactions.create!(
      date: t_data[:date],
      transaction_type: t_data[:type],
      amount: t_data[:amount],
      description: t_data[:description]
    )
    puts "✅ Created transaction: #{transaction.description} - ₹#{transaction.amount}"
  end
  
  # Recalculate all balances
  Transaction.recalculate_all_balances!
  
  puts "✅ Created #{admin.transactions.count} transactions for admin user"
end

puts "🎉 Seeding complete!"
