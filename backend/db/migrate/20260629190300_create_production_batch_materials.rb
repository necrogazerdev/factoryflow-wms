class CreateProductionBatchMaterials < ActiveRecord::Migration[7.0]
  def change
    create_table :production_batch_materials do |t|
      t.references :production_batch, null: false, foreign_key: true
      t.references :material_issue_item, null: true, foreign_key: true
      t.references :item, null: false, foreign_key: true
      t.references :unit, null: false, foreign_key: true
      t.decimal :quantity_used, precision: 14, scale: 3, null: false, default: 0
      t.string :lot_number
      t.date :expiry_date
      t.text :notes

      t.timestamps
    end

    add_index :production_batch_materials, [:production_batch_id, :item_id], name: "idx_batch_materials_on_batch_and_item"
  end
end
