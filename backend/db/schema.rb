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

ActiveRecord::Schema[7.0].define(version: 2026_06_29_160200) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "item_categories", force: :cascade do |t|
    t.string "name", null: false
    t.string "code", null: false
    t.text "description"
    t.string "status", default: "active", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_item_categories_on_code", unique: true
    t.index ["status"], name: "index_item_categories_on_status"
  end

  create_table "items", force: :cascade do |t|
    t.string "sku", null: false
    t.string "name", null: false
    t.string "item_type", null: false
    t.bigint "item_category_id", null: false
    t.bigint "unit_id", null: false
    t.decimal "minimum_stock", precision: 12, scale: 3, default: "0.0", null: false
    t.boolean "track_lot", default: false, null: false
    t.boolean "track_expiry", default: false, null: false
    t.string "status", default: "active", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["item_category_id"], name: "index_items_on_item_category_id"
    t.index ["item_type"], name: "index_items_on_item_type"
    t.index ["sku"], name: "index_items_on_sku", unique: true
    t.index ["status"], name: "index_items_on_status"
    t.index ["unit_id"], name: "index_items_on_unit_id"
  end

  create_table "locations", force: :cascade do |t|
    t.bigint "warehouse_id", null: false
    t.string "code", null: false
    t.string "name", null: false
    t.string "zone"
    t.string "rack"
    t.string "bin"
    t.string "status", default: "active", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["status"], name: "index_locations_on_status"
    t.index ["warehouse_id", "code"], name: "index_locations_on_warehouse_id_and_code", unique: true
    t.index ["warehouse_id"], name: "index_locations_on_warehouse_id"
  end

  create_table "quality_checks", force: :cascade do |t|
    t.string "qc_number", null: false
    t.string "qc_type", null: false
    t.string "result", null: false
    t.bigint "receiving_id"
    t.bigint "receiving_item_id"
    t.bigint "item_id"
    t.decimal "quantity_checked", precision: 14, scale: 3, default: "0.0", null: false
    t.decimal "quantity_passed", precision: 14, scale: 3, default: "0.0", null: false
    t.decimal "quantity_rejected", precision: 14, scale: 3, default: "0.0", null: false
    t.text "notes"
    t.datetime "checked_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["checked_at"], name: "index_quality_checks_on_checked_at"
    t.index ["item_id"], name: "index_quality_checks_on_item_id"
    t.index ["qc_number"], name: "index_quality_checks_on_qc_number", unique: true
    t.index ["qc_type"], name: "index_quality_checks_on_qc_type"
    t.index ["receiving_id"], name: "index_quality_checks_on_receiving_id"
    t.index ["receiving_item_id"], name: "index_quality_checks_on_receiving_item_id"
    t.index ["result"], name: "index_quality_checks_on_result"
  end

  create_table "receiving_items", force: :cascade do |t|
    t.bigint "receiving_id", null: false
    t.bigint "item_id", null: false
    t.bigint "unit_id", null: false
    t.decimal "expected_quantity", precision: 14, scale: 3, default: "0.0", null: false
    t.decimal "received_quantity", precision: 14, scale: 3, default: "0.0", null: false
    t.decimal "accepted_quantity", precision: 14, scale: 3, default: "0.0", null: false
    t.decimal "rejected_quantity", precision: 14, scale: 3, default: "0.0", null: false
    t.string "lot_number"
    t.date "expiry_date"
    t.string "qc_status", default: "pending", null: false
    t.text "rejection_note"
    t.datetime "qc_checked_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["expiry_date"], name: "index_receiving_items_on_expiry_date"
    t.index ["item_id"], name: "index_receiving_items_on_item_id"
    t.index ["lot_number"], name: "index_receiving_items_on_lot_number"
    t.index ["qc_status"], name: "index_receiving_items_on_qc_status"
    t.index ["receiving_id"], name: "index_receiving_items_on_receiving_id"
    t.index ["unit_id"], name: "index_receiving_items_on_unit_id"
  end

  create_table "receivings", force: :cascade do |t|
    t.string "receiving_number", null: false
    t.bigint "supplier_id", null: false
    t.date "received_date", null: false
    t.string "status", default: "draft", null: false
    t.text "remarks"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["received_date"], name: "index_receivings_on_received_date"
    t.index ["receiving_number"], name: "index_receivings_on_receiving_number", unique: true
    t.index ["status"], name: "index_receivings_on_status"
    t.index ["supplier_id"], name: "index_receivings_on_supplier_id"
  end

  create_table "suppliers", force: :cascade do |t|
    t.string "name", null: false
    t.string "code", null: false
    t.string "contact_person"
    t.string "phone"
    t.string "email"
    t.text "address"
    t.string "status", default: "active", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_suppliers_on_code", unique: true
    t.index ["status"], name: "index_suppliers_on_status"
  end

  create_table "units", force: :cascade do |t|
    t.string "name", null: false
    t.string "code", null: false
    t.text "description"
    t.string "status", default: "active", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_units_on_code", unique: true
    t.index ["status"], name: "index_units_on_status"
  end

  create_table "warehouses", force: :cascade do |t|
    t.string "name", null: false
    t.string "code", null: false
    t.text "address"
    t.string "status", default: "active", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_warehouses_on_code", unique: true
    t.index ["status"], name: "index_warehouses_on_status"
  end

  add_foreign_key "items", "item_categories"
  add_foreign_key "items", "units"
  add_foreign_key "locations", "warehouses"
  add_foreign_key "quality_checks", "items"
  add_foreign_key "quality_checks", "receiving_items"
  add_foreign_key "quality_checks", "receivings"
  add_foreign_key "receiving_items", "items"
  add_foreign_key "receiving_items", "receivings"
  add_foreign_key "receiving_items", "units"
  add_foreign_key "receivings", "suppliers"
end
