class CreateRecipeMaterials < ActiveRecord::Migration[7.0]
  def change
    create_table :recipe_materials do |t|
      t.references :recipe, null: false, foreign_key: true
      t.references :material_item, null: false, foreign_key: { to_table: :items }
      t.references :unit, null: false, foreign_key: true
      t.decimal :quantity, precision: 14, scale: 6, null: false, default: 0
      t.string :material_role, null: false, default: "ingredient"
      t.text :notes

      t.timestamps
    end

    add_index :recipe_materials, [:recipe_id, :material_item_id], unique: true, name: "idx_recipe_materials_recipe_item"
    add_index :recipe_materials, :material_role
  end
end
