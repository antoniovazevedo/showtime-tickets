class AddCategoryAndReferenceToTicket < ActiveRecord::Migration[8.1]
  def change
    add_column :tickets, :category, :string, null: false, default: "general"
    add_check_constraint :tickets, "category IN ('general', 'invite')", name: "tickets_category_valid"
    add_column :tickets, :reference_number, :integer, null: false
    add_index :tickets, [ :event_id, :reference_number ], unique: true
  end
end
