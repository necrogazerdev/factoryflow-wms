class CreateItems < ActiveRecord::Migration[7.0]
  def change
    create_table :items do |t|
      t.string :sku, null: false
      t.string :name, null: false
      t.string :item_type, null: false
      t.references :item_category, null: false, foreign_key: true
      t.references :unit, null: false, foreign_key: true
      t.decimal :minimum_stock, precision: 12, scale: 3, null: false, default: 0
      t.boolean :track_lot, null: false, default: false
      t.boolean :track_expiry, null: false, default: false
      t.string :status, null: false, default: "active"

      t.timestamps
    end

    add_index :items, :sku, unique: true
    add_index :items, :item_type
    add_index :items, :status
  end
end
