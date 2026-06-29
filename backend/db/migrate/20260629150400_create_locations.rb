class CreateLocations < ActiveRecord::Migration[7.0]
  def change
    create_table :locations do |t|
      t.references :warehouse, null: false, foreign_key: true
      t.string :code, null: false
      t.string :name, null: false
      t.string :zone
      t.string :rack
      t.string :bin
      t.string :status, null: false, default: "active"

      t.timestamps
    end

    add_index :locations, [:warehouse_id, :code], unique: true
    add_index :locations, :status
  end
end
