class CreateSuppliers < ActiveRecord::Migration[7.0]
  def change
    create_table :suppliers do |t|
      t.string :name, null: false
      t.string :code, null: false
      t.string :contact_person
      t.string :phone
      t.string :email
      t.text :address
      t.string :status, null: false, default: "active"

      t.timestamps
    end

    add_index :suppliers, :code, unique: true
    add_index :suppliers, :status
  end
end
