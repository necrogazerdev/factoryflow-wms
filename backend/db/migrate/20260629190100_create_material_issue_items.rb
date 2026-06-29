class CreateMaterialIssueItems < ActiveRecord::Migration[7.0]
  def change
    create_table :material_issue_items do |t|
      t.references :material_issue, null: false, foreign_key: true
      t.references :production_request_material, null: false, foreign_key: true
      t.references :item, null: false, foreign_key: true
      t.references :unit, null: false, foreign_key: true
      t.references :inventory, null: false, foreign_key: true
      t.references :source_location, null: false, foreign_key: { to_table: :locations }
      t.decimal :required_quantity, precision: 14, scale: 3, null: false, default: 0
      t.decimal :issue_quantity, precision: 14, scale: 3, null: false, default: 0
      t.string :lot_number
      t.date :expiry_date
      t.string :status, null: false, default: "pending"
      t.text :notes

      t.timestamps
    end

    add_index :material_issue_items, :status
    add_index :material_issue_items, [:material_issue_id, :item_id]
  end
end
