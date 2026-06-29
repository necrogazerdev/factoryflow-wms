module Api
  module V1
    class StockMovementsController < ApplicationController
      def index
        movements = StockMovement.includes(:item, :unit, :source_location, :destination_location, :receiving, :receiving_item, :finished_goods_receipt, :delivery_order, :delivery_item).ordered
        movements = movements.where(movement_type: params[:movement_type]) if params[:movement_type].present?
        movements = movements.where(item_id: params[:item_id]) if params[:item_id].present?
        movements = movements.where(receiving_id: params[:receiving_id]) if params[:receiving_id].present?

        if params[:q].present?
          query = "%#{params[:q]}%"
          movements = movements.joins(:item).where(
            "stock_movements.movement_number ILIKE :query OR items.sku ILIKE :query OR items.name ILIKE :query OR stock_movements.lot_number ILIKE :query",
            query: query
          )
        end

        render json: { data: movements.map { |movement| serialize_stock_movement(movement) } }
      end

      def show
        render json: { data: serialize_stock_movement(stock_movement) }
      end

      private

      def stock_movement
        @stock_movement ||= StockMovement.includes(:item, :unit, :source_location, :destination_location, :receiving, :receiving_item, :finished_goods_receipt, :delivery_order, :delivery_item).find(params[:id])
      end

      def serialize_stock_movement(record)
        record.as_json(only: [
          :id,
          :movement_number,
          :movement_type,
          :item_id,
          :unit_id,
          :inventory_id,
          :source_location_id,
          :destination_location_id,
          :receiving_id,
          :receiving_item_id,
          :finished_goods_receipt_id,
          :delivery_order_id,
          :delivery_item_id,
          :quantity,
          :lot_number,
          :expiry_date,
          :reference_type,
          :reference_id,
          :notes,
          :occurred_at,
          :created_at,
          :updated_at
        ]).merge(
          item: record.item&.as_json(only: [:id, :sku, :name, :item_type]),
          unit: record.unit&.as_json(only: [:id, :name, :code]),
          source_location: serialize_location(record.source_location),
          destination_location: serialize_location(record.destination_location),
          receiving: record.receiving&.as_json(only: [:id, :receiving_number, :status]),
          finished_goods_receipt: record.finished_goods_receipt&.as_json(only: [:id, :receipt_number, :status]),
          delivery_order: record.delivery_order&.as_json(only: [:id, :delivery_number, :status])
        )
      end

      def serialize_location(location)
        return nil if location.blank?

        location.as_json(only: [:id, :code, :name]).merge(full_code: location.full_code)
      end
    end
  end
end
