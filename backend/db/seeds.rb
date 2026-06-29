def upsert_by_code(model, code, attributes)
  record = model.find_or_initialize_by(code: code)
  record.assign_attributes(attributes.merge(code: code))
  record.save!
  record
end

puts "Seeding FactoryFlow WMS master data..."

units = {
  kg: upsert_by_code(Unit, "kg", name: "Kilogram", description: "Weight unit for solid raw materials", status: "active"),
  liter: upsert_by_code(Unit, "liter", name: "Liter", description: "Volume unit for liquids", status: "active"),
  ml: upsert_by_code(Unit, "ml", name: "Milliliter", description: "Small volume unit for recipe/BOM", status: "active"),
  pcs: upsert_by_code(Unit, "pcs", name: "Pieces", description: "Counting unit for packaging materials", status: "active"),
  bottle: upsert_by_code(Unit, "bottle", name: "Bottle", description: "Finished goods bottle unit", status: "active"),
  carton: upsert_by_code(Unit, "carton", name: "Carton", description: "Delivery carton unit", status: "active")
}

categories = {
  coffee: upsert_by_code(ItemCategory, "RAW-COFFEE", name: "Coffee Raw Material", description: "Coffee based ingredients", status: "active"),
  dairy: upsert_by_code(ItemCategory, "RAW-DAIRY", name: "Dairy Raw Material", description: "Milk and dairy ingredients", status: "active"),
  syrup: upsert_by_code(ItemCategory, "RAW-SYRUP", name: "Syrup & Sweetener", description: "Sweetener and flavor syrup materials", status: "active"),
  water: upsert_by_code(ItemCategory, "RAW-WATER", name: "Water", description: "Filtered water materials", status: "active"),
  packaging: upsert_by_code(ItemCategory, "PACKAGING", name: "Packaging Material", description: "Bottle, cap, label, carton, and packaging supplies", status: "active"),
  finished_good: upsert_by_code(ItemCategory, "FINISHED-GOOD", name: "Finished Goods", description: "Ready to sell bottled coffee products", status: "active")
}

upsert_by_code(Supplier, "SUP-KOPI", name: "PT Kopi Nusantara", contact_person: "Raka Pratama", phone: "0812-1000-0001", email: "sales@kopinusantara.test", address: "Temanggung, Central Java", status: "active")
upsert_by_code(Supplier, "SUP-DAIRY", name: "CV Dairy Segar", contact_person: "Mira Santoso", phone: "0812-1000-0002", email: "order@dairysegar.test", address: "Sleman, DI Yogyakarta", status: "active")
upsert_by_code(Supplier, "SUP-PACK", name: "PT Botol Prima", contact_person: "Hendra Wijaya", phone: "0812-1000-0003", email: "hello@botolprima.test", address: "Bekasi, West Java", status: "active")
upsert_by_code(Supplier, "SUP-SYRUP", name: "UD Syrup Aroma", contact_person: "Dewi Lestari", phone: "0812-1000-0004", email: "sales@syrupaneka.test", address: "Bantul, DI Yogyakarta", status: "active")

raw_wh = upsert_by_code(Warehouse, "RAW-WH", name: "Raw Material Warehouse", address: "Factory Area A", status: "active")
fg_wh = upsert_by_code(Warehouse, "FG-WH", name: "Finished Goods Warehouse", address: "Factory Area B", status: "active")
qc_wh = upsert_by_code(Warehouse, "QC-HOLD", name: "QC Hold Area", address: "Inspection Area", status: "active")

locations = [
  [raw_wh, "A-R01-B01", "Raw Material Rack 01 Bin 01", "A", "R01", "B01"],
  [raw_wh, "A-R01-B02", "Raw Material Rack 01 Bin 02", "A", "R01", "B02"],
  [raw_wh, "COLD-R01-B01", "Cold Storage Rack 01 Bin 01", "Cold", "R01", "B01"],
  [fg_wh, "A-R01-B01", "Finished Goods Rack 01 Bin 01", "A", "R01", "B01"],
  [fg_wh, "A-R01-B02", "Finished Goods Rack 01 Bin 02", "A", "R01", "B02"],
  [qc_wh, "HOLD-R01-B01", "QC Hold Rack 01 Bin 01", "Hold", "R01", "B01"]
]

locations.each do |warehouse, code, name, zone, rack, bin|
  location = Location.find_or_initialize_by(warehouse: warehouse, code: code)
  location.assign_attributes(name: name, zone: zone, rack: rack, bin: bin, status: "active")
  location.save!
end

items = [
  { sku: "RM-ESP-001", name: "Espresso Concentrate", item_type: "raw_material", item_category: categories[:coffee], unit: units[:liter], minimum_stock: 20, track_lot: true, track_expiry: true },
  { sku: "RM-WTR-001", name: "Filtered Water", item_type: "raw_material", item_category: categories[:water], unit: units[:liter], minimum_stock: 100, track_lot: false, track_expiry: false },
  { sku: "RM-MILK-001", name: "Fresh Milk / UHT Milk", item_type: "raw_material", item_category: categories[:dairy], unit: units[:liter], minimum_stock: 50, track_lot: true, track_expiry: true },
  { sku: "RM-PALM-001", name: "Gula Aren Syrup", item_type: "raw_material", item_category: categories[:syrup], unit: units[:liter], minimum_stock: 20, track_lot: true, track_expiry: true },
  { sku: "RM-SUGAR-001", name: "Simple Syrup", item_type: "raw_material", item_category: categories[:syrup], unit: units[:liter], minimum_stock: 20, track_lot: true, track_expiry: true },
  { sku: "RM-RUMS-001", name: "Rum Flavor Syrup", item_type: "raw_material", item_category: categories[:syrup], unit: units[:liter], minimum_stock: 10, track_lot: true, track_expiry: true },
  { sku: "RM-HZNT-001", name: "Hazelnut Syrup", item_type: "raw_material", item_category: categories[:syrup], unit: units[:liter], minimum_stock: 10, track_lot: true, track_expiry: true },
  { sku: "RM-ORNG-001", name: "Orange Syrup", item_type: "raw_material", item_category: categories[:syrup], unit: units[:liter], minimum_stock: 10, track_lot: true, track_expiry: true },
  { sku: "PM-BTL-250", name: "Bottle 250ml", item_type: "packaging_material", item_category: categories[:packaging], unit: units[:pcs], minimum_stock: 500, track_lot: false, track_expiry: false },
  { sku: "PM-CAP-001", name: "Bottle Cap", item_type: "packaging_material", item_category: categories[:packaging], unit: units[:pcs], minimum_stock: 500, track_lot: false, track_expiry: false },
  { sku: "PM-LBL-KSGA", name: "Label Kopi Susu Gula Aren", item_type: "packaging_material", item_category: categories[:packaging], unit: units[:pcs], minimum_stock: 500, track_lot: false, track_expiry: false },
  { sku: "PM-LBL-KSRM", name: "Label Kopi Susu Rum", item_type: "packaging_material", item_category: categories[:packaging], unit: units[:pcs], minimum_stock: 500, track_lot: false, track_expiry: false },
  { sku: "PM-LBL-KSOG", name: "Label Kopi Susu Original", item_type: "packaging_material", item_category: categories[:packaging], unit: units[:pcs], minimum_stock: 500, track_lot: false, track_expiry: false },
  { sku: "PM-LBL-AMRC", name: "Label Americano", item_type: "packaging_material", item_category: categories[:packaging], unit: units[:pcs], minimum_stock: 500, track_lot: false, track_expiry: false },
  { sku: "PM-LBL-LBCK", name: "Label Long Black", item_type: "packaging_material", item_category: categories[:packaging], unit: units[:pcs], minimum_stock: 500, track_lot: false, track_expiry: false },
  { sku: "PM-LBL-KSHZ", name: "Label Kopi Susu Hazelnut", item_type: "packaging_material", item_category: categories[:packaging], unit: units[:pcs], minimum_stock: 500, track_lot: false, track_expiry: false },
  { sku: "PM-LBL-AMOJ", name: "Label Americano Orange Syrup", item_type: "packaging_material", item_category: categories[:packaging], unit: units[:pcs], minimum_stock: 500, track_lot: false, track_expiry: false },
  { sku: "PM-BOX-024", name: "Carton Box 24 Bottles", item_type: "packaging_material", item_category: categories[:packaging], unit: units[:pcs], minimum_stock: 100, track_lot: false, track_expiry: false },
  { sku: "FG-KSGA-250", name: "Kopi Susu Gula Aren 250ml", item_type: "finished_good", item_category: categories[:finished_good], unit: units[:bottle], minimum_stock: 200, track_lot: true, track_expiry: true },
  { sku: "FG-KSRM-250", name: "Kopi Susu Rum 250ml", item_type: "finished_good", item_category: categories[:finished_good], unit: units[:bottle], minimum_stock: 200, track_lot: true, track_expiry: true },
  { sku: "FG-KSOG-250", name: "Kopi Susu Original 250ml", item_type: "finished_good", item_category: categories[:finished_good], unit: units[:bottle], minimum_stock: 200, track_lot: true, track_expiry: true },
  { sku: "FG-AMRC-250", name: "Americano 250ml", item_type: "finished_good", item_category: categories[:finished_good], unit: units[:bottle], minimum_stock: 200, track_lot: true, track_expiry: true },
  { sku: "FG-LBCK-250", name: "Long Black 250ml", item_type: "finished_good", item_category: categories[:finished_good], unit: units[:bottle], minimum_stock: 200, track_lot: true, track_expiry: true },
  { sku: "FG-KSHZ-250", name: "Kopi Susu Hazelnut 250ml", item_type: "finished_good", item_category: categories[:finished_good], unit: units[:bottle], minimum_stock: 200, track_lot: true, track_expiry: true },
  { sku: "FG-AMOJ-250", name: "Americano Orange Syrup 250ml", item_type: "finished_good", item_category: categories[:finished_good], unit: units[:bottle], minimum_stock: 200, track_lot: true, track_expiry: true }
]

items.each do |attributes|
  item = Item.find_or_initialize_by(sku: attributes[:sku])
  item.assign_attributes(attributes.merge(status: "active"))
  item.save!
end

puts "Done. Units: #{Unit.count}, Categories: #{ItemCategory.count}, Suppliers: #{Supplier.count}, Warehouses: #{Warehouse.count}, Locations: #{Location.count}, Items: #{Item.count}"

puts "Seeding Phase 3 receiving and incoming QC sample data..."

coffee_supplier = Supplier.find_by!(code: "SUP-KOPI")
syrup_supplier = Supplier.find_by!(code: "SUP-SYRUP")
packaging_supplier = Supplier.find_by!(code: "SUP-PACK")

espresso = Item.find_by!(sku: "RM-ESP-001")
gula_aren = Item.find_by!(sku: "RM-PALM-001")
bottle = Item.find_by!(sku: "PM-BTL-250")
cap = Item.find_by!(sku: "PM-CAP-001")

sample_receiving = Receiving.find_or_initialize_by(receiving_number: "RCV-SAMPLE-0001")
sample_receiving.assign_attributes(
  supplier: coffee_supplier,
  received_date: Date.current,
  status: "qc_pending",
  remarks: "Sample receiving for incoming QC flow."
)
sample_receiving.save!

[
  { item: espresso, unit: espresso.unit, expected_quantity: 25, received_quantity: 25, lot_number: "LOT-ESP-001", expiry_date: 6.months.from_now.to_date },
  { item: gula_aren, unit: gula_aren.unit, expected_quantity: 20, received_quantity: 18, lot_number: "LOT-GA-001", expiry_date: 8.months.from_now.to_date }
].each do |attributes|
  receiving_item = ReceivingItem.find_or_initialize_by(receiving: sample_receiving, item: attributes[:item])
  receiving_item.assign_attributes(attributes.merge(qc_status: "pending"))
  receiving_item.save!
end

packaging_receiving = Receiving.find_or_initialize_by(receiving_number: "RCV-SAMPLE-0002")
packaging_receiving.assign_attributes(
  supplier: packaging_supplier,
  received_date: Date.current,
  status: "draft",
  remarks: "Draft packaging receiving for bottle and cap materials."
)
packaging_receiving.save!

[
  { item: bottle, unit: bottle.unit, expected_quantity: 1_000, received_quantity: 1_000 },
  { item: cap, unit: cap.unit, expected_quantity: 1_000, received_quantity: 1_000 }
].each do |attributes|
  receiving_item = ReceivingItem.find_or_initialize_by(receiving: packaging_receiving, item: attributes[:item])
  receiving_item.assign_attributes(attributes.merge(qc_status: "pending"))
  receiving_item.save!
end

puts "Done Phase 3. Receivings: #{Receiving.count}, Receiving Items: #{ReceivingItem.count}, Quality Checks: #{QualityCheck.count}"

puts "Seeding Phase 4 put away queue sample data..."

sample_espresso_item = ReceivingItem.find_by(receiving: sample_receiving, item: espresso)
if sample_espresso_item&.qc_status == "pending"
  sample_espresso_item.apply_incoming_qc!(
    accepted_quantity: sample_espresso_item.received_quantity,
    rejected_quantity: 0,
    notes: "Seeded as QC passed for put away demo."
  )
end

sample_gula_item = ReceivingItem.find_by(receiving: sample_receiving, item: gula_aren)
if sample_gula_item&.qc_status == "pending"
  accepted_quantity = [sample_gula_item.received_quantity - 1, 0].max
  rejected_quantity = sample_gula_item.received_quantity - accepted_quantity
  sample_gula_item.apply_incoming_qc!(
    accepted_quantity: accepted_quantity,
    rejected_quantity: rejected_quantity,
    notes: "Seeded as partial pass for put away demo."
  )
end

puts "Done Phase 4. Put Away Queue: #{ReceivingItem.put_away_queue.count}, Inventories: #{Inventory.count}, Stock Movements: #{StockMovement.count}"

puts "Seeding Phase 5 Recipe/BOM and Production Request sample data..."

raw_location = Location.find_by!(warehouse: raw_wh, code: "A-R01-B01")
cold_location = Location.find_by!(warehouse: raw_wh, code: "COLD-R01-B01")
packaging_location = Location.find_by!(warehouse: raw_wh, code: "A-R01-B02")

inventory_seed = [
  ["RM-ESP-001", cold_location, 120, "LOT-ESP-DEMO", 6.months.from_now.to_date],
  ["RM-WTR-001", raw_location, 600, nil, nil],
  ["RM-MILK-001", cold_location, 200, "LOT-MILK-DEMO", 2.months.from_now.to_date],
  ["RM-PALM-001", raw_location, 40, "LOT-PALM-DEMO", 8.months.from_now.to_date],
  ["RM-SUGAR-001", raw_location, 40, "LOT-SUGAR-DEMO", 8.months.from_now.to_date],
  ["RM-RUMS-001", raw_location, 15, "LOT-RUM-DEMO", 8.months.from_now.to_date],
  ["RM-HZNT-001", raw_location, 20, "LOT-HZNT-DEMO", 8.months.from_now.to_date],
  ["RM-ORNG-001", raw_location, 5, "LOT-ORNG-DEMO", 8.months.from_now.to_date],
  ["PM-BTL-250", packaging_location, 2500, nil, nil],
  ["PM-CAP-001", packaging_location, 2500, nil, nil],
  ["PM-LBL-KSGA", packaging_location, 1000, nil, nil],
  ["PM-LBL-KSRM", packaging_location, 1000, nil, nil],
  ["PM-LBL-KSOG", packaging_location, 1000, nil, nil],
  ["PM-LBL-AMRC", packaging_location, 1000, nil, nil],
  ["PM-LBL-LBCK", packaging_location, 1000, nil, nil],
  ["PM-LBL-KSHZ", packaging_location, 1000, nil, nil],
  ["PM-LBL-AMOJ", packaging_location, 400, nil, nil],
  ["PM-BOX-024", packaging_location, 200, nil, nil]
]

inventory_seed.each do |sku, location, quantity, lot_number, expiry_date|
  item = Item.find_by!(sku: sku)
  inventory = Inventory.find_or_initialize_by(
    item: item,
    location: location,
    lot_number: lot_number,
    expiry_date: expiry_date,
    status: "active"
  )
  inventory.assign_attributes(
    inventory_type: item.item_type,
    available_quantity: quantity,
    reserved_quantity: 0,
    damaged_quantity: 0
  )
  inventory.save!
end

def upsert_recipe(finished_good_sku, name, materials)
  finished_good = Item.find_by!(sku: finished_good_sku)
  recipe = Recipe.find_or_initialize_by(finished_good: finished_good, version: "v1")
  recipe.assign_attributes(
    name: name,
    output_quantity: 1,
    status: "active",
    notes: "Default recipe per 1 bottle for FactoryFlow MVP."
  )
  recipe.save!

  materials.each do |material_sku, quantity, role|
    material_item = Item.find_by!(sku: material_sku)
    recipe_material = RecipeMaterial.find_or_initialize_by(recipe: recipe, material_item: material_item)
    recipe_material.assign_attributes(
      unit: material_item.unit,
      quantity: quantity,
      material_role: role,
      notes: nil
    )
    recipe_material.save!
  end

  recipe
end

recipes = {
  ksga: upsert_recipe("FG-KSGA-250", "Kopi Susu Gula Aren 250ml Recipe", [
    ["RM-ESP-001", 0.040, "main_ingredient"],
    ["RM-MILK-001", 0.160, "liquid_base"],
    ["RM-PALM-001", 0.030, "sweetener"],
    ["RM-WTR-001", 0.020, "liquid_base"],
    ["PM-BTL-250", 1, "packaging"],
    ["PM-CAP-001", 1, "packaging"],
    ["PM-LBL-KSGA", 1, "label"]
  ]),
  ksrm: upsert_recipe("FG-KSRM-250", "Kopi Susu Rum 250ml Recipe", [
    ["RM-ESP-001", 0.040, "main_ingredient"],
    ["RM-MILK-001", 0.160, "liquid_base"],
    ["RM-RUMS-001", 0.025, "flavoring"],
    ["RM-SUGAR-001", 0.010, "sweetener"],
    ["RM-WTR-001", 0.015, "liquid_base"],
    ["PM-BTL-250", 1, "packaging"],
    ["PM-CAP-001", 1, "packaging"],
    ["PM-LBL-KSRM", 1, "label"]
  ]),
  ksog: upsert_recipe("FG-KSOG-250", "Kopi Susu Original 250ml Recipe", [
    ["RM-ESP-001", 0.040, "main_ingredient"],
    ["RM-MILK-001", 0.170, "liquid_base"],
    ["RM-SUGAR-001", 0.025, "sweetener"],
    ["RM-WTR-001", 0.015, "liquid_base"],
    ["PM-BTL-250", 1, "packaging"],
    ["PM-CAP-001", 1, "packaging"],
    ["PM-LBL-KSOG", 1, "label"]
  ]),
  amrc: upsert_recipe("FG-AMRC-250", "Americano 250ml Recipe", [
    ["RM-ESP-001", 0.050, "main_ingredient"],
    ["RM-WTR-001", 0.200, "liquid_base"],
    ["PM-BTL-250", 1, "packaging"],
    ["PM-CAP-001", 1, "packaging"],
    ["PM-LBL-AMRC", 1, "label"]
  ]),
  lbck: upsert_recipe("FG-LBCK-250", "Long Black 250ml Recipe", [
    ["RM-ESP-001", 0.060, "main_ingredient"],
    ["RM-WTR-001", 0.190, "liquid_base"],
    ["PM-BTL-250", 1, "packaging"],
    ["PM-CAP-001", 1, "packaging"],
    ["PM-LBL-LBCK", 1, "label"]
  ]),
  kshz: upsert_recipe("FG-KSHZ-250", "Kopi Susu Hazelnut 250ml Recipe", [
    ["RM-ESP-001", 0.040, "main_ingredient"],
    ["RM-MILK-001", 0.160, "liquid_base"],
    ["RM-HZNT-001", 0.025, "flavoring"],
    ["RM-SUGAR-001", 0.010, "sweetener"],
    ["RM-WTR-001", 0.015, "liquid_base"],
    ["PM-BTL-250", 1, "packaging"],
    ["PM-CAP-001", 1, "packaging"],
    ["PM-LBL-KSHZ", 1, "label"]
  ]),
  amoj: upsert_recipe("FG-AMOJ-250", "Americano Orange Syrup 250ml Recipe", [
    ["RM-ESP-001", 0.050, "main_ingredient"],
    ["RM-WTR-001", 0.175, "liquid_base"],
    ["RM-ORNG-001", 0.025, "flavoring"],
    ["PM-BTL-250", 1, "packaging"],
    ["PM-CAP-001", 1, "packaging"],
    ["PM-LBL-AMOJ", 1, "label"]
  ])
}

ready_request = ProductionRequest.find_or_initialize_by(request_number: "PR-SAMPLE-0001")
ready_request.assign_attributes(
  recipe: recipes[:ksga],
  finished_good: recipes[:ksga].finished_good,
  target_quantity: 500,
  requested_date: Date.current,
  planned_start_date: 2.days.from_now.to_date,
  status: "draft",
  notes: "Seeded production request with enough material stock."
)
ready_request.save!
ready_request.refresh_material_requirements!

shortage_request = ProductionRequest.find_or_initialize_by(request_number: "PR-SAMPLE-0002")
shortage_request.assign_attributes(
  recipe: recipes[:amoj],
  finished_good: recipes[:amoj].finished_good,
  target_quantity: 400,
  requested_date: Date.current,
  planned_start_date: 3.days.from_now.to_date,
  status: "draft",
  notes: "Seeded production request with orange syrup shortage."
)
shortage_request.save!
shortage_request.refresh_material_requirements!

puts "Done Phase 5. Recipes: #{Recipe.count}, Recipe Materials: #{RecipeMaterial.count}, Production Requests: #{ProductionRequest.count}"

puts "Seeding Phase 6 Material Issue and Production Batch sample data..."

if MaterialIssue.where(production_request: ready_request, status: "issued").none?
  ready_request.assign_attributes(
    status: "draft",
    target_quantity: 500,
    notes: "Seeded approved production request ready for material issue."
  )
  ready_request.save!
  ready_request.refresh_material_requirements!
  ready_request.approve! if ready_request.status == "ready"
end

puts "Done Phase 6. Material Issue Queue: #{MaterialIssue.issue_queue.count}, Material Issues: #{MaterialIssue.count}, Production Batches: #{ProductionBatch.count}"

puts "Seeding Super Sprint Final MVP sample data..."

fg_location = Location.find_by!(warehouse: fg_wh, code: "A-R01-B01")
ksga_fg = Item.find_by!(sku: "FG-KSGA-250")

# Create an end-to-end sample batch from the ready production request so Final QC and Delivery pages are not empty.
ready_request.reload
ready_request.approve! if ready_request.status == "ready"

sample_issue = MaterialIssue.where(production_request: ready_request).where.not(status: "cancelled").first
unless sample_issue
  sample_issue = MaterialIssue.create!(production_request: ready_request, notes: "Seeded issue for final MVP demo.")
  sample_issue.prepare_items!
end

if sample_issue.status == "draft"
  begin
    sample_issue.issue!
  rescue ActiveRecord::RecordInvalid => error
    puts "Skipped seeded material issue execution: #{error.record.errors.full_messages.join(', ')}"
  end
end

sample_batch = sample_issue.production_batch || ProductionBatch.find_by(production_request: ready_request)
if sample_batch
  sample_batch.start! if sample_batch.status == "material_issued"

  if %w[in_progress material_issued].include?(sample_batch.status)
    sample_batch.complete_production!(
      actual_quantity: 480,
      rejected_quantity: 20,
      lot_number: "LOT-FG-KSGA-DEMO",
      expiry_date: 6.months.from_now.to_date,
      notes: "Seeded production output for final MVP demo."
    )
  end

  receipt = sample_batch.finished_goods_receipt
  if receipt&.status == "qc_pending"
    receipt.apply_final_qc!(
      passed_quantity: 470,
      rejected_quantity: 10,
      location: fg_location,
      notes: "Seeded final QC result for final MVP demo."
    )
  end
end

fg_inventory = Inventory.finished_goods.active.where(item: ksga_fg).order(created_at: :desc).first
if fg_inventory && DeliveryOrder.where(delivery_number: "DO-SAMPLE-0001").none?
  delivery = DeliveryOrder.create!(
    delivery_number: "DO-SAMPLE-0001",
    customer_name: "Toko Maju Jaya",
    customer_phone: "0812-0000-0001",
    delivery_address: "Jl. Kopi Nusantara No. 8, Yogyakarta",
    notes: "Seeded finished goods delivery order."
  )

  delivery.delivery_items.create!(
    inventory: fg_inventory,
    item: fg_inventory.item,
    unit: fg_inventory.item.unit,
    location: fg_inventory.location,
    requested_quantity: 120,
    lot_number: fg_inventory.lot_number,
    expiry_date: fg_inventory.expiry_date,
    notes: "Seeded delivery item for demo."
  )
end

puts "Done Super Sprint. FGR: #{FinishedGoodsReceipt.count}, Delivery Orders: #{DeliveryOrder.count}, FG Inventory Records: #{Inventory.finished_goods.count}"
