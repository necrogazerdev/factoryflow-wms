class CreateWarehouses < ActiveRecord::Migration[7.0]
  def change
    create_table :warehouses do |t|
      t.string :name, null: false
      t.string :code, null: false
      t.text :address
      t.string :status, null: false, default: "active"

      t.timestamps
    end

    add_index :warehouses, :code, unique: true
    add_index :warehouses, :status
  end
end
