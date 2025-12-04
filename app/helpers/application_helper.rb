module ApplicationHelper
  def number_with_delimiter(number)
    number.to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1,').reverse
  end
  
  def currency(amount)
    "Rs #{number_with_delimiter(amount)}"
  end
  
  # Check if in admin mode (viewing all users)
  def admin_mode?
    current_user&.admin? && (session[:dashboard_user_id] || 'all') == 'all'
  end
  
  def transaction_type_class(type)
    case type
    when 'income'
      'bg-green-100 text-green-800 dark:bg-green-900 dark:text-green-200'
    when 'expense'
      'bg-red-100 text-red-800 dark:bg-red-900 dark:text-red-200'
    when 'loan_taken'
      'bg-orange-100 text-orange-800 dark:bg-orange-900 dark:text-orange-200'
    when 'loan_returned'
      'bg-blue-100 text-blue-800 dark:bg-blue-900 dark:text-blue-200'
    when 'transfer'
      'bg-purple-100 text-purple-800 dark:bg-purple-900 dark:text-purple-200'
    else
      'bg-gray-100 text-gray-800 dark:bg-gray-900 dark:text-gray-200'
    end
  end
  
  def transaction_amount_class(type)
    case type
    when 'income'
      'text-green-600 dark:text-green-400'
    when 'expense'
      'text-red-600 dark:text-red-400'
    when 'loan_taken'
      'text-orange-600 dark:text-orange-400'
    when 'loan_returned'
      'text-blue-600 dark:text-blue-400'
    when 'transfer'
      'text-purple-600 dark:text-purple-400'
    else
      'text-gray-600 dark:text-gray-400'
    end
  end
  
  def transaction_amount_sign(type)
    case type
    when 'income', 'loan_taken'
      '+'
    when 'expense', 'loan_returned', 'transfer'
      '-'
    else
      ''
    end
  end
  
end

