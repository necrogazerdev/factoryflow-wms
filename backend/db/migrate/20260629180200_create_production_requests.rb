class CreateProductionRequests < ActiveRecord::Migration[7.0]
  def change
    create_table :production_requests do |t|
      t.string :request_number, null: false
      t.references :recipe, null: false, foreign_key: true
      t.references :finished_good, null: false, foreign_key: { to_table: :items }
      t.decimal :target_quantity, precision: 14, scale: 3, null: false, default: 0
      t.string :status, null: false, default: "draft"
      t.date :requested_date, null: false
      t.date :planned_start_date
      t.text :notes

      t.timestamps
    end

    add_index :production_requests, :request_number, unique: true
    add_index :production_requests, :status
    add_index :production_requests, :requested_date
  end
end
