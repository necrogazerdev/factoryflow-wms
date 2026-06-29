class CreateQualityChecks < ActiveRecord::Migration[7.0]
  def change
    create_table :quality_checks do |t|
      t.string :qc_number, null: false
      t.string :qc_type, null: false
      t.string :result, null: false
      t.references :receiving, foreign_key: true
      t.references :receiving_item, foreign_key: true
      t.references :item, foreign_key: true
      t.decimal :quantity_checked, precision: 14, scale: 3, null: false, default: 0
      t.decimal :quantity_passed, precision: 14, scale: 3, null: false, default: 0
      t.decimal :quantity_rejected, precision: 14, scale: 3, null: false, default: 0
      t.text :notes
      t.datetime :checked_at, null: false

      t.timestamps
    end

    add_index :quality_checks, :qc_number, unique: true
    add_index :quality_checks, :qc_type
    add_index :quality_checks, :result
    add_index :quality_checks, :checked_at
  end
end
