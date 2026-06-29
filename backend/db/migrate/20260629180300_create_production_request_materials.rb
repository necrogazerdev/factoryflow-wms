class CreateProductionRequestMaterials < ActiveRecord::Migration[7.0]
  def change
    create_table :production_request_materials do |t|
      t.references :production_request, null: false, foreign_key: true
      t.references :recipe_material, foreign_key: true
      t.references :item, null: false, foreign_key: true
      t.references :unit, null: false, foreign_key: true
      t.decimal :required_quantity, precision: 14, scale: 3, null: false, default: 0
      t.decimal :available_quantity, precision: 14, scale: 3, null: false, default: 0
      t.decimal :shortage_quantity, precision: 14, scale: 3, null: false, default: 0
      t.string :status, null: false, default: "available"
      t.text :notes

      t.timestamps
    end

    add_index :production_request_materials, [:production_request_id, :item_id], unique: true, name: "idx_pr_materials_request_item"
    add_index :production_request_materials, :status
  end
end
