class CreateRecipes < ActiveRecord::Migration[7.0]
  def change
    create_table :recipes do |t|
      t.references :finished_good, null: false, foreign_key: { to_table: :items }
      t.string :name, null: false
      t.string :version, null: false, default: "v1"
      t.decimal :output_quantity, precision: 14, scale: 3, null: false, default: 1
      t.string :status, null: false, default: "active"
      t.text :notes

      t.timestamps
    end

    add_index :recipes, [:finished_good_id, :version], unique: true
    add_index :recipes, :status
  end
end
