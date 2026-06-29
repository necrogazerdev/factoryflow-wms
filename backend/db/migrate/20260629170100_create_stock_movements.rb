class CreateStockMovements < ActiveRecord::Migration[7.0]
  def change
    create_table :stock_movements do |t|
      t.string :movement_number, null: false
      t.string :movement_type, null: false
      t.references :item, null: false, foreign_key: true
      t.references :unit, null: false, foreign_key: true
      t.references :inventory, foreign_key: true
      t.references :source_location, foreign_key: { to_table: :locations }
      t.references :destination_location, foreign_key: { to_table: :locations }
      t.references :receiving, foreign_key: true
      t.references :receiving_item, foreign_key: true
      t.decimal :quantity, precision: 14, scale: 3, null: false, default: 0
      t.string :lot_number
      t.date :expiry_date
      t.string :reference_type
      t.bigint :reference_id
      t.text :notes
      t.datetime :occurred_at, null: false

      t.timestamps
    end

    add_index :stock_movements, :movement_number, unique: true
    add_index :stock_movements, :movement_type
    add_index :stock_movements, :occurred_at
    add_index :stock_movements, [:reference_type, :reference_id]
  end
end
