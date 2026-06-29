class CreateDeliveryOrders < ActiveRecord::Migration[7.0]
  def change
    create_table :delivery_orders do |t|
      t.string :delivery_number, null: false
      t.string :customer_name, null: false
      t.string :customer_phone
      t.text :delivery_address
      t.string :status, null: false, default: "draft"
      t.datetime :reserved_at
      t.datetime :shipped_at
      t.text :notes

      t.timestamps
    end

    add_index :delivery_orders, :delivery_number, unique: true
    add_index :delivery_orders, :status
  end
end
