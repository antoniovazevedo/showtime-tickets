class AddPriceToEvent < ActiveRecord::Migration[8.1]
  def change
    add_column :events, :price_cents, :integer, null: false, default: 0
    add_check_constraint :events, "price_cents >= 0", name: "events_price_cents_non_negative"
  end
end
