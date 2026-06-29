class CreateInventories < ActiveRecord::Migration[7.0]
  def change
    create_table :inventories do |t|
      t.references :item, null: false, foreign_key: true
      t.references :location, null: false, foreign_key: true
      t.string :inventory_type, null: false, default: "raw_material"
      t.decimal :available_quantity, precision: 14, scale: 3, null: false, default: 0
      t.decimal :reserved_quantity, precision: 14, scale: 3, null: false, default: 0
      t.decimal :damaged_quantity, precision: 14, scale: 3, null: false, default: 0
      t.string :lot_number
      t.date :expiry_date
      t.string :status, null: false, default: "active"

      t.timestamps
    end

    add_index :inventories, :inventory_type
    add_index :inventories, :status
    add_index :inventories, [:item_id, :location_id, :lot_number, :expiry_date, :status], name: "idx_inventory_item_location_lot_expiry_status"
  end
end
