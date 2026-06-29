class AddSuperSprintReferencesToStockMovements < ActiveRecord::Migration[7.0]
  def change
    add_reference :stock_movements, :finished_goods_receipt, foreign_key: true
    add_reference :stock_movements, :delivery_order, foreign_key: true
    add_reference :stock_movements, :delivery_item, foreign_key: true
  end
end
