class CreateReceivingItems < ActiveRecord::Migration[7.0]
  def change
    create_table :receiving_items do |t|
      t.references :receiving, null: false, foreign_key: true
      t.references :item, null: false, foreign_key: true
      t.references :unit, null: false, foreign_key: true
      t.decimal :expected_quantity, precision: 14, scale: 3, null: false, default: 0
      t.decimal :received_quantity, precision: 14, scale: 3, null: false, default: 0
      t.decimal :accepted_quantity, precision: 14, scale: 3, null: false, default: 0
      t.decimal :rejected_quantity, precision: 14, scale: 3, null: false, default: 0
      t.string :lot_number
      t.date :expiry_date
      t.string :qc_status, null: false, default: "pending"
      t.text :rejection_note
      t.datetime :qc_checked_at

      t.timestamps
    end

    add_index :receiving_items, :qc_status
    add_index :receiving_items, :lot_number
    add_index :receiving_items, :expiry_date
  end
end
