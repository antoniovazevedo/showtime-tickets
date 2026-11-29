class AddSeatsToTicket < ActiveRecord::Migration[8.1]
  def change
    add_column :tickets, :seats, :integer, null: false, default: 1
    add_check_constraint :tickets, "seats > 0", name: "tickets_seats_positive"
  end
end
