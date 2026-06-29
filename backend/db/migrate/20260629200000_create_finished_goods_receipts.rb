class CreateFinishedGoodsReceipts < ActiveRecord::Migration[7.0]
  def change
    create_table :finished_goods_receipts do |t|
      t.string :receipt_number, null: false
      t.references :production_batch, null: false, foreign_key: true
      t.references :finished_good, null: false, foreign_key: { to_table: :items }
      t.references :unit, null: false, foreign_key: true
      t.decimal :target_quantity, precision: 14, scale: 3, null: false, default: 0
      t.decimal :actual_quantity, precision: 14, scale: 3, null: false, default: 0
      t.decimal :production_rejected_quantity, precision: 14, scale: 3, null: false, default: 0
      t.decimal :qc_passed_quantity, precision: 14, scale: 3, null: false, default: 0
      t.decimal :qc_rejected_quantity, precision: 14, scale: 3, null: false, default: 0
      t.string :status, null: false, default: "qc_pending"
      t.string :lot_number
      t.date :expiry_date
      t.datetime :received_at
      t.datetime :qc_completed_at
      t.text :notes

      t.timestamps
    end

    add_index :finished_goods_receipts, :receipt_number, unique: true
    add_index :finished_goods_receipts, :status
    add_index :finished_goods_receipts, :lot_number
  end
end
