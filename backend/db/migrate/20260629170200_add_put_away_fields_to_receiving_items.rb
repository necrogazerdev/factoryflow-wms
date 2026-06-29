class AddPutAwayFieldsToReceivingItems < ActiveRecord::Migration[7.0]
  def change
    add_column :receiving_items, :put_away_quantity, :decimal, precision: 14, scale: 3, null: false, default: 0
    add_column :receiving_items, :put_away_status, :string, null: false, default: "pending"
    add_column :receiving_items, :put_away_completed_at, :datetime

    add_index :receiving_items, :put_away_status
  end
end
