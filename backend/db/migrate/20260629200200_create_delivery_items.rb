class CreateDeliveryItems < ActiveRecord::Migration[7.0]
  def change
    create_table :delivery_items do |t|
      t.references :delivery_order, null: false, foreign_key: true
      t.references :item, null: false, foreign_key: true
      t.references :unit, null: false, foreign_key: true
      t.references :inventory, null: false, foreign_key: true
      t.references :location, null: false, foreign_key: true
      t.decimal :requested_quantity, precision: 14, scale: 3, null: false, default: 0
      t.decimal :reserved_quantity, precision: 14, scale: 3, null: false, default: 0
      t.decimal :shipped_quantity, precision: 14, scale: 3, null: false, default: 0
      t.string :lot_number
      t.date :expiry_date
      t.string :status, null: false, default: "pending"
      t.text :notes

      t.timestamps
    end

    add_index :delivery_items, :status
    add_index :delivery_items, [:delivery_order_id, :item_id]
  end
end
