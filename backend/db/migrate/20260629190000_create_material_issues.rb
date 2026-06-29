class CreateMaterialIssues < ActiveRecord::Migration[7.0]
  def change
    create_table :material_issues do |t|
      t.string :issue_number, null: false
      t.references :production_request, null: false, foreign_key: true
      t.string :status, null: false, default: "draft"
      t.datetime :issued_at
      t.text :notes

      t.timestamps
    end

    add_index :material_issues, :issue_number, unique: true
    add_index :material_issues, :status
  end
end
