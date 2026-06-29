class CreateReceivings < ActiveRecord::Migration[7.0]
  def change
    create_table :receivings do |t|
      t.string :receiving_number, null: false
      t.references :supplier, null: false, foreign_key: true
      t.date :received_date, null: false
      t.string :status, null: false, default: "draft"
      t.text :remarks

      t.timestamps
    end

    add_index :receivings, :receiving_number, unique: true
    add_index :receivings, :status
    add_index :receivings, :received_date
  end
end
