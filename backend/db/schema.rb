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

ActiveRecord::Schema[7.0].define(version: 2026_06_29_200300) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "delivery_items", force: :cascade do |t|
    t.bigint "delivery_order_id", null: false
    t.bigint "item_id", null: false
    t.bigint "unit_id", null: false
    t.bigint "inventory_id", null: false
    t.bigint "location_id", null: false
    t.decimal "requested_quantity", precision: 14, scale: 3, default: "0.0", null: false
    t.decimal "reserved_quantity", precision: 14, scale: 3, default: "0.0", null: false
    t.decimal "shipped_quantity", precision: 14, scale: 3, default: "0.0", null: false
    t.string "lot_number"
    t.date "expiry_date"
    t.string "status", default: "pending", null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["delivery_order_id", "item_id"], name: "index_delivery_items_on_delivery_order_id_and_item_id"
    t.index ["delivery_order_id"], name: "index_delivery_items_on_delivery_order_id"
    t.index ["inventory_id"], name: "index_delivery_items_on_inventory_id"
    t.index ["item_id"], name: "index_delivery_items_on_item_id"
    t.index ["location_id"], name: "index_delivery_items_on_location_id"
    t.index ["status"], name: "index_delivery_items_on_status"
    t.index ["unit_id"], name: "index_delivery_items_on_unit_id"
  end

  create_table "delivery_orders", force: :cascade do |t|
    t.string "delivery_number", null: false
    t.string "customer_name", null: false
    t.string "customer_phone"
    t.text "delivery_address"
    t.string "status", default: "draft", null: false
    t.datetime "reserved_at"
    t.datetime "shipped_at"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["delivery_number"], name: "index_delivery_orders_on_delivery_number", unique: true
    t.index ["status"], name: "index_delivery_orders_on_status"
  end

  create_table "finished_goods_receipts", force: :cascade do |t|
    t.string "receipt_number", null: false
    t.bigint "production_batch_id", null: false
    t.bigint "finished_good_id", null: false
    t.bigint "unit_id", null: false
    t.decimal "target_quantity", precision: 14, scale: 3, default: "0.0", null: false
    t.decimal "actual_quantity", precision: 14, scale: 3, default: "0.0", null: false
    t.decimal "production_rejected_quantity", precision: 14, scale: 3, default: "0.0", null: false
    t.decimal "qc_passed_quantity", precision: 14, scale: 3, default: "0.0", null: false
    t.decimal "qc_rejected_quantity", precision: 14, scale: 3, default: "0.0", null: false
    t.string "status", default: "qc_pending", null: false
    t.string "lot_number"
    t.date "expiry_date"
    t.datetime "received_at"
    t.datetime "qc_completed_at"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["finished_good_id"], name: "index_finished_goods_receipts_on_finished_good_id"
    t.index ["lot_number"], name: "index_finished_goods_receipts_on_lot_number"
    t.index ["production_batch_id"], name: "index_finished_goods_receipts_on_production_batch_id"
    t.index ["receipt_number"], name: "index_finished_goods_receipts_on_receipt_number", unique: true
    t.index ["status"], name: "index_finished_goods_receipts_on_status"
    t.index ["unit_id"], name: "index_finished_goods_receipts_on_unit_id"
  end

  create_table "inventories", force: :cascade do |t|
    t.bigint "item_id", null: false
    t.bigint "location_id", null: false
    t.string "inventory_type", default: "raw_material", null: false
    t.decimal "available_quantity", precision: 14, scale: 3, default: "0.0", null: false
    t.decimal "reserved_quantity", precision: 14, scale: 3, default: "0.0", null: false
    t.decimal "damaged_quantity", precision: 14, scale: 3, default: "0.0", null: false
    t.string "lot_number"
    t.date "expiry_date"
    t.string "status", default: "active", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["inventory_type"], name: "index_inventories_on_inventory_type"
    t.index ["item_id", "location_id", "lot_number", "expiry_date", "status"], name: "idx_inventory_item_location_lot_expiry_status"
    t.index ["item_id"], name: "index_inventories_on_item_id"
    t.index ["location_id"], name: "index_inventories_on_location_id"
    t.index ["status"], name: "index_inventories_on_status"
  end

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

  create_table "material_issue_items", force: :cascade do |t|
    t.bigint "material_issue_id", null: false
    t.bigint "production_request_material_id", null: false
    t.bigint "item_id", null: false
    t.bigint "unit_id", null: false
    t.bigint "inventory_id", null: false
    t.bigint "source_location_id", null: false
    t.decimal "required_quantity", precision: 14, scale: 3, default: "0.0", null: false
    t.decimal "issue_quantity", precision: 14, scale: 3, default: "0.0", null: false
    t.string "lot_number"
    t.date "expiry_date"
    t.string "status", default: "pending", null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["inventory_id"], name: "index_material_issue_items_on_inventory_id"
    t.index ["item_id"], name: "index_material_issue_items_on_item_id"
    t.index ["material_issue_id", "item_id"], name: "index_material_issue_items_on_material_issue_id_and_item_id"
    t.index ["material_issue_id"], name: "index_material_issue_items_on_material_issue_id"
    t.index ["production_request_material_id"], name: "index_material_issue_items_on_production_request_material_id"
    t.index ["source_location_id"], name: "index_material_issue_items_on_source_location_id"
    t.index ["status"], name: "index_material_issue_items_on_status"
    t.index ["unit_id"], name: "index_material_issue_items_on_unit_id"
  end

  create_table "material_issues", force: :cascade do |t|
    t.string "issue_number", null: false
    t.bigint "production_request_id", null: false
    t.string "status", default: "draft", null: false
    t.datetime "issued_at"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["issue_number"], name: "index_material_issues_on_issue_number", unique: true
    t.index ["production_request_id"], name: "index_material_issues_on_production_request_id"
    t.index ["status"], name: "index_material_issues_on_status"
  end

  create_table "production_batch_materials", force: :cascade do |t|
    t.bigint "production_batch_id", null: false
    t.bigint "material_issue_item_id"
    t.bigint "item_id", null: false
    t.bigint "unit_id", null: false
    t.decimal "quantity_used", precision: 14, scale: 3, default: "0.0", null: false
    t.string "lot_number"
    t.date "expiry_date"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["item_id"], name: "index_production_batch_materials_on_item_id"
    t.index ["material_issue_item_id"], name: "index_production_batch_materials_on_material_issue_item_id"
    t.index ["production_batch_id", "item_id"], name: "idx_batch_materials_on_batch_and_item"
    t.index ["production_batch_id"], name: "index_production_batch_materials_on_production_batch_id"
    t.index ["unit_id"], name: "index_production_batch_materials_on_unit_id"
  end

  create_table "production_batches", force: :cascade do |t|
    t.string "batch_number", null: false
    t.bigint "production_request_id", null: false
    t.bigint "material_issue_id"
    t.bigint "recipe_id", null: false
    t.bigint "finished_good_id", null: false
    t.decimal "target_quantity", precision: 14, scale: 3, default: "0.0", null: false
    t.decimal "actual_output_quantity", precision: 14, scale: 3, default: "0.0", null: false
    t.decimal "rejected_quantity", precision: 14, scale: 3, default: "0.0", null: false
    t.string "status", default: "material_issued", null: false
    t.date "start_date"
    t.date "end_date"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["batch_number"], name: "index_production_batches_on_batch_number", unique: true
    t.index ["finished_good_id"], name: "index_production_batches_on_finished_good_id"
    t.index ["material_issue_id"], name: "index_production_batches_on_material_issue_id"
    t.index ["production_request_id"], name: "index_production_batches_on_production_request_id"
    t.index ["recipe_id"], name: "index_production_batches_on_recipe_id"
    t.index ["status"], name: "index_production_batches_on_status"
  end

  create_table "production_request_materials", force: :cascade do |t|
    t.bigint "production_request_id", null: false
    t.bigint "recipe_material_id"
    t.bigint "item_id", null: false
    t.bigint "unit_id", null: false
    t.decimal "required_quantity", precision: 14, scale: 3, default: "0.0", null: false
    t.decimal "available_quantity", precision: 14, scale: 3, default: "0.0", null: false
    t.decimal "shortage_quantity", precision: 14, scale: 3, default: "0.0", null: false
    t.string "status", default: "available", null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["item_id"], name: "index_production_request_materials_on_item_id"
    t.index ["production_request_id", "item_id"], name: "idx_pr_materials_request_item", unique: true
    t.index ["production_request_id"], name: "index_production_request_materials_on_production_request_id"
    t.index ["recipe_material_id"], name: "index_production_request_materials_on_recipe_material_id"
    t.index ["status"], name: "index_production_request_materials_on_status"
    t.index ["unit_id"], name: "index_production_request_materials_on_unit_id"
  end

  create_table "production_requests", force: :cascade do |t|
    t.string "request_number", null: false
    t.bigint "recipe_id", null: false
    t.bigint "finished_good_id", null: false
    t.decimal "target_quantity", precision: 14, scale: 3, default: "0.0", null: false
    t.string "status", default: "draft", null: false
    t.date "requested_date", null: false
    t.date "planned_start_date"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["finished_good_id"], name: "index_production_requests_on_finished_good_id"
    t.index ["recipe_id"], name: "index_production_requests_on_recipe_id"
    t.index ["request_number"], name: "index_production_requests_on_request_number", unique: true
    t.index ["requested_date"], name: "index_production_requests_on_requested_date"
    t.index ["status"], name: "index_production_requests_on_status"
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
    t.decimal "put_away_quantity", precision: 14, scale: 3, default: "0.0", null: false
    t.string "put_away_status", default: "pending", null: false
    t.datetime "put_away_completed_at"
    t.index ["expiry_date"], name: "index_receiving_items_on_expiry_date"
    t.index ["item_id"], name: "index_receiving_items_on_item_id"
    t.index ["lot_number"], name: "index_receiving_items_on_lot_number"
    t.index ["put_away_status"], name: "index_receiving_items_on_put_away_status"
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

  create_table "recipe_materials", force: :cascade do |t|
    t.bigint "recipe_id", null: false
    t.bigint "material_item_id", null: false
    t.bigint "unit_id", null: false
    t.decimal "quantity", precision: 14, scale: 6, default: "0.0", null: false
    t.string "material_role", default: "ingredient", null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["material_item_id"], name: "index_recipe_materials_on_material_item_id"
    t.index ["material_role"], name: "index_recipe_materials_on_material_role"
    t.index ["recipe_id", "material_item_id"], name: "idx_recipe_materials_recipe_item", unique: true
    t.index ["recipe_id"], name: "index_recipe_materials_on_recipe_id"
    t.index ["unit_id"], name: "index_recipe_materials_on_unit_id"
  end

  create_table "recipes", force: :cascade do |t|
    t.bigint "finished_good_id", null: false
    t.string "name", null: false
    t.string "version", default: "v1", null: false
    t.decimal "output_quantity", precision: 14, scale: 3, default: "1.0", null: false
    t.string "status", default: "active", null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["finished_good_id", "version"], name: "index_recipes_on_finished_good_id_and_version", unique: true
    t.index ["finished_good_id"], name: "index_recipes_on_finished_good_id"
    t.index ["status"], name: "index_recipes_on_status"
  end

  create_table "stock_movements", force: :cascade do |t|
    t.string "movement_number", null: false
    t.string "movement_type", null: false
    t.bigint "item_id", null: false
    t.bigint "unit_id", null: false
    t.bigint "inventory_id"
    t.bigint "source_location_id"
    t.bigint "destination_location_id"
    t.bigint "receiving_id"
    t.bigint "receiving_item_id"
    t.decimal "quantity", precision: 14, scale: 3, default: "0.0", null: false
    t.string "lot_number"
    t.date "expiry_date"
    t.string "reference_type"
    t.bigint "reference_id"
    t.text "notes"
    t.datetime "occurred_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "finished_goods_receipt_id"
    t.bigint "delivery_order_id"
    t.bigint "delivery_item_id"
    t.index ["delivery_item_id"], name: "index_stock_movements_on_delivery_item_id"
    t.index ["delivery_order_id"], name: "index_stock_movements_on_delivery_order_id"
    t.index ["destination_location_id"], name: "index_stock_movements_on_destination_location_id"
    t.index ["finished_goods_receipt_id"], name: "index_stock_movements_on_finished_goods_receipt_id"
    t.index ["inventory_id"], name: "index_stock_movements_on_inventory_id"
    t.index ["item_id"], name: "index_stock_movements_on_item_id"
    t.index ["movement_number"], name: "index_stock_movements_on_movement_number", unique: true
    t.index ["movement_type"], name: "index_stock_movements_on_movement_type"
    t.index ["occurred_at"], name: "index_stock_movements_on_occurred_at"
    t.index ["receiving_id"], name: "index_stock_movements_on_receiving_id"
    t.index ["receiving_item_id"], name: "index_stock_movements_on_receiving_item_id"
    t.index ["reference_type", "reference_id"], name: "index_stock_movements_on_reference_type_and_reference_id"
    t.index ["source_location_id"], name: "index_stock_movements_on_source_location_id"
    t.index ["unit_id"], name: "index_stock_movements_on_unit_id"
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

  add_foreign_key "delivery_items", "delivery_orders"
  add_foreign_key "delivery_items", "inventories"
  add_foreign_key "delivery_items", "items"
  add_foreign_key "delivery_items", "locations"
  add_foreign_key "delivery_items", "units"
  add_foreign_key "finished_goods_receipts", "items", column: "finished_good_id"
  add_foreign_key "finished_goods_receipts", "production_batches"
  add_foreign_key "finished_goods_receipts", "units"
  add_foreign_key "inventories", "items"
  add_foreign_key "inventories", "locations"
  add_foreign_key "items", "item_categories"
  add_foreign_key "items", "units"
  add_foreign_key "locations", "warehouses"
  add_foreign_key "material_issue_items", "inventories"
  add_foreign_key "material_issue_items", "items"
  add_foreign_key "material_issue_items", "locations", column: "source_location_id"
  add_foreign_key "material_issue_items", "material_issues"
  add_foreign_key "material_issue_items", "production_request_materials"
  add_foreign_key "material_issue_items", "units"
  add_foreign_key "material_issues", "production_requests"
  add_foreign_key "production_batch_materials", "items"
  add_foreign_key "production_batch_materials", "material_issue_items"
  add_foreign_key "production_batch_materials", "production_batches"
  add_foreign_key "production_batch_materials", "units"
  add_foreign_key "production_batches", "items", column: "finished_good_id"
  add_foreign_key "production_batches", "material_issues"
  add_foreign_key "production_batches", "production_requests"
  add_foreign_key "production_batches", "recipes"
  add_foreign_key "production_request_materials", "items"
  add_foreign_key "production_request_materials", "production_requests"
  add_foreign_key "production_request_materials", "recipe_materials"
  add_foreign_key "production_request_materials", "units"
  add_foreign_key "production_requests", "items", column: "finished_good_id"
  add_foreign_key "production_requests", "recipes"
  add_foreign_key "quality_checks", "items"
  add_foreign_key "quality_checks", "receiving_items"
  add_foreign_key "quality_checks", "receivings"
  add_foreign_key "receiving_items", "items"
  add_foreign_key "receiving_items", "receivings"
  add_foreign_key "receiving_items", "units"
  add_foreign_key "receivings", "suppliers"
  add_foreign_key "recipe_materials", "items", column: "material_item_id"
  add_foreign_key "recipe_materials", "recipes"
  add_foreign_key "recipe_materials", "units"
  add_foreign_key "recipes", "items", column: "finished_good_id"
  add_foreign_key "stock_movements", "delivery_items"
  add_foreign_key "stock_movements", "delivery_orders"
  add_foreign_key "stock_movements", "finished_goods_receipts"
  add_foreign_key "stock_movements", "inventories"
  add_foreign_key "stock_movements", "items"
  add_foreign_key "stock_movements", "locations", column: "destination_location_id"
  add_foreign_key "stock_movements", "locations", column: "source_location_id"
  add_foreign_key "stock_movements", "receiving_items"
  add_foreign_key "stock_movements", "receivings"
  add_foreign_key "stock_movements", "units"
end
