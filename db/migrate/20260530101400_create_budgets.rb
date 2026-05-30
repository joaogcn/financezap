class CreateBudgets < ActiveRecord::Migration[8.1]
  def change
    create_table :budgets do |t|
      t.references :user, null: false, foreign_key: true
      t.references :category, null: false, foreign_key: true
      t.decimal :limit_amount, precision: 12, scale: 2, null: false
      t.integer :month, null: false
      t.integer :year, null: false

      t.timestamps
    end

    add_index :budgets, [ :user_id, :category_id, :month, :year ], unique: true
  end
end
