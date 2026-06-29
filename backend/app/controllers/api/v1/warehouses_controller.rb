module Api
  module V1
    class WarehousesController < ApplicationController
      def index
        warehouses = Warehouse.ordered
        warehouses = warehouses.where(status: params[:status]) if params[:status].present?
        warehouses = warehouses.where("name ILIKE :query OR code ILIKE :query", query: "%#{params[:q]}%") if params[:q].present?

        render json: { data: warehouses.map { |warehouse| serialize_warehouse(warehouse) } }
      end

      def show
        render json: { data: serialize_warehouse(warehouse) }
      end

      def create
        new_warehouse = Warehouse.new(warehouse_params)

        if new_warehouse.save
          render json: { data: serialize_warehouse(new_warehouse) }, status: :created
        else
          render_validation_error(new_warehouse)
        end
      end

      def update
        if warehouse.update(warehouse_params)
          render json: { data: serialize_warehouse(warehouse) }
        else
          render_validation_error(warehouse)
        end
      end

      def destroy
        if warehouse.destroy
          head :no_content
        else
          render_validation_error(warehouse)
        end
      end

      private

      def warehouse
        @warehouse ||= Warehouse.find(params[:id])
      end

      def warehouse_params
        params.require(:warehouse).permit(:name, :code, :address, :status)
      end

      def serialize_warehouse(warehouse)
        warehouse.as_json(only: [:id, :name, :code, :address, :status, :created_at, :updated_at])
      end
    end
  end
end
