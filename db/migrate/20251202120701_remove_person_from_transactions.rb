class RemovePersonFromTransactions < ActiveRecord::Migration[8.1]
  def change
    remove_reference :transactions, :person, foreign_key: true if column_exists?(:transactions, :person_id)
  end
end
