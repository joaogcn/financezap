class CreateExpenses < ActiveRecord::Migration[8.1]
  def change
    create_table :expenses do |t|
      t.references :user, null: false, foreign_key: true
      t.references :category, null: false, foreign_key: true
      t.references :whats_app_group, null: false, foreign_key: true
      t.string :description, null: false
      t.decimal :value, precision: 12, scale: 2, null: false
      t.date :expense_date, null: false
      t.text :raw_message

      t.timestamps
    end

    add_index :expenses, :expense_date
  end
end
