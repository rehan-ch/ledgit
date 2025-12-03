# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "🌱 Seeding database..."

# Clear existing data (optional - comment out if you want to keep existing data)
# Transaction.destroy_all
# User.where.not(email: ['admin@ledgit.com', 'user@ledgit.com']).destroy_all

# Create admin user
admin = User.find_or_create_by!(email: "admin@ledgit.com") do |user|
  user.name = "Admin User"
  user.password = "password123"
  user.password_confirmation = "password123"
  user.role = "admin"
end
puts "✅ Created admin user: #{admin.email}"

# Create regular users
users_data = [
  # Excel import users
  { email: "rehan@ledgit.com", name: "Rehan", role: "user" },
  { email: "sajid@ledgit.com", name: "Sajid", role: "user" },
  { email: "yasir@ledgit.com", name: "Yasir", role: "user" }
]

users_data.each do |user_data|
  user = User.find_or_create_by!(email: user_data[:email]) do |u|
    u.name = user_data[:name]
    u.password = "password123"
    u.password_confirmation = "password123"
    u.role = user_data[:role]
  end
  puts "✅ Created user: #{user.name} (#{user.email})"
end

# # Get all users for transaction creation
# all_users = User.all

# # Transaction templates for variety
# transaction_templates = {
#   income: [
#     { description: "Salary", amount_range: 30000..80000 },
#     { description: "Freelance Work", amount_range: 5000..25000 },
#     { description: "Investment Returns", amount_range: 2000..15000 },
#     { description: "Bonus", amount_range: 10000..50000 },
#     { description: "Side Project Payment", amount_range: 3000..20000 },
#     { description: "Rental Income", amount_range: 15000..30000 },
#     { description: "Consulting Fee", amount_range: 8000..30000 },
#     { description: "Refund", amount_range: 500..5000 }
#   ],
#   expense: [
#     { description: "Rent", amount_range: 10000..25000 },
#     { description: "Groceries", amount_range: 2000..8000 },
#     { description: "Utilities", amount_range: 1500..5000 },
#     { description: "Transportation", amount_range: 1000..4000 },
#     { description: "Dining Out", amount_range: 500..3000 },
#     { description: "Shopping", amount_range: 1000..10000 },
#     { description: "Medical Expenses", amount_range: 2000..15000 },
#     { description: "Entertainment", amount_range: 500..5000 },
#     { description: "Internet & Phone", amount_range: 1000..3000 },
#     { description: "Insurance", amount_range: 2000..8000 },
#     { description: "Education", amount_range: 5000..30000 },
#     { description: "Home Maintenance", amount_range: 2000..10000 }
#   ],
#   loan_taken: [
#     { description: "Personal Loan from Bank", amount_range: 50000..200000 },
#     { description: "Loan from Friend", amount_range: 5000..50000 },
#     { description: "Credit Card Cash Advance", amount_range: 10000..100000 },
#     { description: "Business Loan", amount_range: 100000..500000 },
#     { description: "Emergency Loan", amount_range: 10000..100000 }
#   ],
#   loan_returned: [
#     { description: "Loan Repayment to Bank", amount_range: 5000..50000 },
#     { description: "Returned to Friend", amount_range: 2000..20000 },
#     { description: "Credit Card Payment", amount_range: 5000..50000 },
#     { description: "Partial Loan Repayment", amount_range: 10000..100000 },
#     { description: "Final Loan Settlement", amount_range: 20000..200000 }
#   ]
# }

# # Generate transactions for each user
# all_users.each do |user|
#   # Skip if user already has transactions
#   next if user.transactions.count > 0
  
#   puts "\n📊 Generating transactions for #{user.name}..."
  
#   # Generate transactions for the last 6 months
#   base_date = Date.today - 6.months
#   transaction_count = 0
  
#   # Generate 2-4 transactions per month for 6 months
#   (0..5).each do |month_offset|
#     month_start = base_date + month_offset.months
#     month_end = month_start.end_of_month
    
#     # Income transactions (2-3 per month)
#     income_count = rand(2..3)
#     income_count.times do
#       template = transaction_templates[:income].sample
#       amount = rand(template[:amount_range])
#       date = rand(month_start..month_end)
      
#       user.transactions.create!(
#         date: date,
#         transaction_type: 'income',
#         amount: amount,
#         description: template[:description]
#       )
#       transaction_count += 1
#     end
    
#     # Expense transactions (5-10 per month)
#     expense_count = rand(5..10)
#     expense_count.times do
#       template = transaction_templates[:expense].sample
#       amount = rand(template[:amount_range])
#       date = rand(month_start..month_end)
      
#       user.transactions.create!(
#         date: date,
#         transaction_type: 'expense',
#         amount: amount,
#         description: template[:description]
#       )
#       transaction_count += 1
#     end
    
#     # Loan transactions (occasional)
#     if rand < 0.3 # 30% chance per month
#       if rand < 0.6 # 60% chance of loan taken
#         template = transaction_templates[:loan_taken].sample
#         amount = rand(template[:amount_range])
#         date = rand(month_start..month_end)
        
#         user.transactions.create!(
#           date: date,
#           transaction_type: 'loan_taken',
#           amount: amount,
#           description: template[:description]
#         )
#         transaction_count += 1
#       else # 40% chance of loan returned
#         template = transaction_templates[:loan_returned].sample
#         amount = rand(template[:amount_range])
#         date = rand(month_start..month_end)
        
#         user.transactions.create!(
#           date: date,
#           transaction_type: 'loan_returned',
#           amount: amount,
#           description: template[:description]
#         )
#         transaction_count += 1
#       end
#     end
#   end
  
#   # Add some recent transactions (last 7 days)
#   (0..6).each do |day_offset|
#     date = Date.today - day_offset.days
    
#     # Random transaction on some days
#     if rand < 0.4 # 40% chance per day
#       type = [:income, :expense].sample
#       template = transaction_templates[type].sample
#       amount = rand(template[:amount_range])
      
#       user.transactions.create!(
#         date: date,
#         transaction_type: type.to_s,
#         amount: amount,
#         description: template[:description]
#       )
#       transaction_count += 1
#     end
#   end
  
#   puts "   ✅ Created #{transaction_count} transactions for #{user.name}"
# end

# Recalculate all running balances
puts "\n🔄 Recalculating running balances..."
Transaction.recalculate_all_balances!
puts "   ✅ Running balances recalculated"

# Display summary
puts "\n📈 Database Summary:"
puts "   Users: #{User.count}"
puts "   Transactions: #{Transaction.count}"
puts "   Total Income: Rs #{Transaction.income.sum(:amount)}"
puts "   Total Expense: Rs #{Transaction.expense.sum(:amount)}"
puts "   Total Loan Taken: Rs #{Transaction.loan_taken.sum(:amount)}"
puts "   Total Loan Returned: Rs #{Transaction.loan_returned.sum(:amount)}"

puts "\n🎉 Seeding complete!"
puts "\n📝 Login Credentials:"
puts "   Admin: admin@ledgit.com / password123"
puts "   Users: user@ledgit.com, john@example.com, jane@example.com, etc. / password123"
