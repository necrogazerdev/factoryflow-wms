class CreateProductionBatches < ActiveRecord::Migration[7.0]
  def change
    create_table :production_batches do |t|
      t.string :batch_number, null: false
      t.references :production_request, null: false, foreign_key: true
      t.references :material_issue, null: true, foreign_key: true
      t.references :recipe, null: false, foreign_key: true
      t.references :finished_good, null: false, foreign_key: { to_table: :items }
      t.decimal :target_quantity, precision: 14, scale: 3, null: false, default: 0
      t.decimal :actual_output_quantity, precision: 14, scale: 3, null: false, default: 0
      t.decimal :rejected_quantity, precision: 14, scale: 3, null: false, default: 0
      t.string :status, null: false, default: "material_issued"
      t.date :start_date
      t.date :end_date
      t.text :notes

      t.timestamps
    end

    add_index :production_batches, :batch_number, unique: true
    add_index :production_batches, :status
  end
end
