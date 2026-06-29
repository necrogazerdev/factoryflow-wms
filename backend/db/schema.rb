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

ActiveRecord::Schema[7.0].define(version: 2026_06_29_150500) do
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
end
