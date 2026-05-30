class CreateWhatsAppGroups < ActiveRecord::Migration[8.1]
  def change
    create_table :whats_app_groups do |t|
      t.string :name, null: false
      t.string :group_identifier, null: false

      t.timestamps
    end

    add_index :whats_app_groups, :group_identifier, unique: true
  end
end
