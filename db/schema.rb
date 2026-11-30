# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_11_30_202541) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "events", force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.datetime "starts_at", null: false
    t.datetime "ends_at", null: false
    t.string "location", null: false
    t.integer "capacity", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "price_cents", default: 0, null: false
    t.check_constraint "capacity > 0", name: "events_capacity_positive"
    t.check_constraint "price_cents >= 0", name: "events_price_cents_non_negative"
    t.check_constraint "starts_at < ends_at", name: "events_ends_after_start"
  end

  create_table "tickets", force: :cascade do |t|
    t.bigint "event_id", null: false
    t.string "token", null: false
    t.string "holder_name", null: false
    t.string "holder_email"
    t.string "holder_phone_number"
    t.datetime "checked_in_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "seats", default: 1, null: false
    t.string "category", default: "general", null: false
    t.integer "reference_number", null: false
    t.integer "price_cents", default: 0, null: false
    t.datetime "paid_at"
    t.text "notes"
    t.index ["event_id", "reference_number"], name: "index_tickets_on_event_id_and_reference_number", unique: true
    t.index ["event_id"], name: "index_tickets_on_event_id"
    t.index ["token"], name: "index_tickets_on_token", unique: true
    t.check_constraint "category::text = ANY (ARRAY['general'::character varying, 'invite'::character varying]::text[])", name: "tickets_category_valid"
    t.check_constraint "price_cents >= 0", name: "tickets_price_cents_non_negative"
    t.check_constraint "seats > 0", name: "tickets_seats_positive"
  end

  add_foreign_key "tickets", "events"
end
