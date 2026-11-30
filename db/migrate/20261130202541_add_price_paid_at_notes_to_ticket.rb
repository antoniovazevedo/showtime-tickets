class AddPricePaidAtNotesToTicket < ActiveRecord::Migration[8.1]
  def change
    add_column :tickets, :price_cents, :integer, null: false, default: 0
    add_check_constraint :tickets, "price_cents >= 0", name: "tickets_price_cents_non_negative"
    add_column :tickets, :paid_at, :datetime
    add_column :tickets, :notes, :text
  end
end
