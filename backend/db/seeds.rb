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
