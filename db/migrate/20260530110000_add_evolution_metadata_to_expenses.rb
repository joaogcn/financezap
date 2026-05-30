class AddEvolutionMetadataToExpenses < ActiveRecord::Migration[8.1]
  def change
    add_column :expenses, :external_message_id, :string
    add_column :expenses, :message_remote_jid, :string
    add_column :expenses, :message_sender_jid, :string

    add_index :expenses, [ :whats_app_group_id, :external_message_id ]
  end
end
