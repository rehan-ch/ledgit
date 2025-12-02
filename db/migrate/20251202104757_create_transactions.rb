class CreateTransactions < ActiveRecord::Migration[8.1]
  def change
    create_table :transactions do |t|
      t.date :date, null: false
      t.string :transaction_type, null: false
      t.decimal :amount, precision: 12, scale: 2, null: false
      t.text :description
      t.decimal :running_balance, precision: 12, scale: 2, default: 0.0
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
    
    add_index :transactions, :date
    add_index :transactions, :transaction_type
    add_index :transactions, [:date, :transaction_type]
  end
end
