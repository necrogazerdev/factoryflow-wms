module Api
  module V1
    class ItemsController < ApplicationController
      def index
        items = Item.includes(:item_category, :unit).ordered
        items = items.where(status: params[:status]) if params[:status].present?
        items = items.by_type(params[:item_type]) if params[:item_type].present?
        items = items.where(item_category_id: params[:item_category_id]) if params[:item_category_id].present?
        items = items.where("items.name ILIKE :query OR items.sku ILIKE :query", query: "%#{params[:q]}%") if params[:q].present?

        render json: { data: items.map { |item| serialize_item(item) } }
      end

      def show
        render json: { data: serialize_item(item) }
      end

      def create
        new_item = Item.new(item_params)

        if new_item.save
          render json: { data: serialize_item(new_item) }, status: :created
        else
          render_validation_error(new_item)
        end
      end

      def update
        if item.update(item_params)
          render json: { data: serialize_item(item) }
        else
          render_validation_error(item)
        end
      end

      def destroy
        if item.destroy
          head :no_content
        else
          render_validation_error(item)
        end
      end

      private

      def item
        @item ||= Item.includes(:item_category, :unit).find(params[:id])
      end

      def item_params
        params.require(:item).permit(
          :sku,
          :name,
          :item_type,
          :item_category_id,
          :unit_id,
          :minimum_stock,
          :track_lot,
          :track_expiry,
          :status
        )
      end

      def serialize_item(item)
        item.as_json(only: [:id, :sku, :name, :item_type, :item_category_id, :unit_id, :minimum_stock, :track_lot, :track_expiry, :status, :created_at, :updated_at]).merge(
          item_category: item.item_category&.as_json(only: [:id, :name, :code]),
          unit: item.unit&.as_json(only: [:id, :name, :code])
        )
      end
    end
  end
end
