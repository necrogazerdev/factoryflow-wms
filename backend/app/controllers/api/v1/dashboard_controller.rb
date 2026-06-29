module Api
  module V1
    class DashboardController < ApplicationController
      def summary
        render json: {
          data: {
            raw_material_stock: Inventory.active.where(inventory_type: %w[raw_material packaging_material]).sum(:available_quantity),
            finished_goods_stock: Inventory.active.finished_goods.sum(:available_quantity),
            pending_receiving: Receiving.where(status: %w[draft received qc_pending]).count,
            pending_qc: ReceivingItem.where(qc_status: "pending").count + FinishedGoodsReceipt.where(status: "qc_pending").count,
            active_production_batches: ProductionBatch.where(status: %w[material_issued in_progress qc_pending]).count,
            pending_delivery_orders: DeliveryOrder.where(status: %w[draft reserved]).count,
            recent_stock_movements: StockMovement.includes(:item, :unit).ordered.limit(8).map do |movement|
              movement.as_json(only: [:id, :movement_number, :movement_type, :quantity, :occurred_at]).merge(
                item: movement.item&.as_json(only: [:id, :sku, :name]),
                unit: movement.unit&.as_json(only: [:id, :name, :code])
              )
            end
          }
        }
      end
    end
  end
end