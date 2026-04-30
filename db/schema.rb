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

ActiveRecord::Schema[8.1].define(version: 2026_04_29_000006) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "guest_rooms", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "guest_id", null: false
    t.bigint "room_id", null: false
    t.datetime "updated_at", null: false
    t.index ["guest_id", "room_id"], name: "index_guest_rooms_on_guest_id_and_room_id", unique: true
    t.index ["guest_id"], name: "index_guest_rooms_on_guest_id"
    t.index ["room_id"], name: "index_guest_rooms_on_room_id"
  end

  create_table "guests", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "document"
    t.string "document_type", default: "cpf"
    t.string "email"
    t.string "name", null: false
    t.string "phone"
    t.bigint "reservation_id", null: false
    t.datetime "updated_at", null: false
    t.index ["reservation_id"], name: "index_guests_on_reservation_id"
  end

  create_table "hotels", force: :cascade do |t|
    t.string "address"
    t.string "city"
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.string "phone"
    t.integer "stars", default: 3
    t.string "state", limit: 2
    t.datetime "updated_at", null: false
  end

  create_table "reservation_rooms", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "reservation_id", null: false
    t.bigint "room_id", null: false
    t.datetime "updated_at", null: false
    t.index ["reservation_id", "room_id"], name: "index_reservation_rooms_on_reservation_id_and_room_id", unique: true
    t.index ["reservation_id"], name: "index_reservation_rooms_on_reservation_id"
    t.index ["room_id"], name: "index_reservation_rooms_on_room_id"
  end

  create_table "reservations", force: :cascade do |t|
    t.date "check_in", null: false
    t.date "check_out", null: false
    t.datetime "created_at", null: false
    t.bigint "hotel_id", null: false
    t.text "notes"
    t.string "status", default: "pending", null: false
    t.datetime "updated_at", null: false
    t.index ["hotel_id"], name: "index_reservations_on_hotel_id"
  end

  create_table "rooms", force: :cascade do |t|
    t.integer "capacity", default: 2, null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.bigint "hotel_id", null: false
    t.string "number", null: false
    t.decimal "price_per_night", precision: 10, scale: 2, null: false
    t.string "room_type", default: "double", null: false
    t.datetime "updated_at", null: false
    t.index ["hotel_id", "number"], name: "index_rooms_on_hotel_id_and_number", unique: true
    t.index ["hotel_id"], name: "index_rooms_on_hotel_id"
  end

  add_foreign_key "guest_rooms", "guests"
  add_foreign_key "guest_rooms", "rooms"
  add_foreign_key "guests", "reservations"
  add_foreign_key "reservation_rooms", "reservations"
  add_foreign_key "reservation_rooms", "rooms"
  add_foreign_key "reservations", "hotels"
  add_foreign_key "rooms", "hotels"
end
