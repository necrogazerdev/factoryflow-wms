module Api
  module V1
    class InventoriesController < ApplicationController
      def index
        inventories = Inventory.includes(:item, :location, item: [:unit, :item_category], location: :warehouse).ordered
        inventories = inventories.where(status: params[:status]) if params[:status].present?
        inventories = inventories.where(inventory_type: params[:inventory_type]) if params[:inventory_type].present?
        inventories = inventories.where(location_id: params[:location_id]) if params[:location_id].present?
        inventories = inventories.where(item_id: params[:item_id]) if params[:item_id].present?

        if params[:q].present?
          query = "%#{params[:q]}%"
          inventories = inventories.joins(:item, location: :warehouse).where(
            "items.sku ILIKE :query OR items.name ILIKE :query OR locations.code ILIKE :query OR warehouses.code ILIKE :query OR inventories.lot_number ILIKE :query",
            query: query
          )
        end

        render json: { data: inventories.map { |inventory| serialize_inventory(inventory) } }
      end

      def show
        render json: { data: serialize_inventory(inventory) }
      end

      private

      def inventory
        @inventory ||= Inventory.includes(:item, :location, item: [:unit, :item_category], location: :warehouse).find(params[:id])
      end

      def serialize_inventory(record)
        record.as_json(only: [
          :id,
          :item_id,
          :location_id,
          :inventory_type,
          :available_quantity,
          :reserved_quantity,
          :damaged_quantity,
          :lot_number,
          :expiry_date,
          :status,
          :created_at,
          :updated_at
        ]).merge(
          total_quantity: record.total_quantity,
          item: record.item&.as_json(only: [:id, :sku, :name, :item_type]).merge(
            unit: record.item&.unit&.as_json(only: [:id, :name, :code]),
            item_category: record.item&.item_category&.as_json(only: [:id, :name, :code])
          ),
          location: record.location&.as_json(only: [:id, :code, :name, :zone, :rack, :bin]).merge(
            full_code: record.location&.full_code,
            warehouse: record.location&.warehouse&.as_json(only: [:id, :name, :code])
          )
        )
      end
    end
  end
end
