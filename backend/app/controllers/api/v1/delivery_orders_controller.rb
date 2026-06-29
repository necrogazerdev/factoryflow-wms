module Api
  module V1
    class DeliveryOrdersController < ApplicationController
      def index
        orders = DeliveryOrder.includes(delivery_items: [:item, :unit, :inventory, location: :warehouse]).ordered
        orders = orders.where(status: params[:status]) if params[:status].present?

        if params[:q].present?
          query = "%#{params[:q]}%"
          orders = orders.where(
            "delivery_orders.delivery_number ILIKE :query OR delivery_orders.customer_name ILIKE :query OR delivery_orders.customer_phone ILIKE :query",
            query: query
          )
        end

        render json: { data: orders.map { |order| serialize_delivery_order(order, include_items: true) } }
      end

      def show
        render json: { data: serialize_delivery_order(delivery_order, include_items: true) }
      end

      def create
        order = DeliveryOrder.new(delivery_order_attributes)

        DeliveryOrder.transaction do
          order.save!
          build_delivery_items(order)
        end

        render json: { data: serialize_delivery_order(order.reload, include_items: true) }, status: :created
      rescue ActiveRecord::RecordInvalid => error
        render_validation_error(error.record)
      end

      def update
        if delivery_order.status != "draft"
          delivery_order.errors.add(:base, "Only draft delivery order can be updated")
          return render_validation_error(delivery_order)
        end

        DeliveryOrder.transaction do
          delivery_order.update!(delivery_order_attributes)
          delivery_order.delivery_items.destroy_all
          build_delivery_items(delivery_order)
        end

        render json: { data: serialize_delivery_order(delivery_order.reload, include_items: true) }
      rescue ActiveRecord::RecordInvalid => error
        render_validation_error(error.record)
      end

      def reserve
        delivery_order.reserve!
        render json: { data: serialize_delivery_order(delivery_order.reload, include_items: true) }
      rescue ActiveRecord::RecordInvalid => error
        render_validation_error(error.record)
      end

      def ship
        delivery_order.ship!
        render json: { data: serialize_delivery_order(delivery_order.reload, include_items: true) }
      rescue ActiveRecord::RecordInvalid => error
        render_validation_error(error.record)
      end

      def cancel
        delivery_order.cancel!
        render json: { data: serialize_delivery_order(delivery_order.reload, include_items: true) }
      rescue ActiveRecord::RecordInvalid => error
        render_validation_error(error.record)
      end

      def destroy
        if delivery_order.status != "draft"
          delivery_order.errors.add(:base, "Only draft delivery order can be deleted")
          return render_validation_error(delivery_order)
        end

        delivery_order.destroy!
        head :no_content
      end

      private

      def delivery_order
        @delivery_order ||= DeliveryOrder.includes(delivery_items: [:item, :unit, :inventory, location: :warehouse]).find(params[:id])
      end

      def delivery_order_params
        params.require(:delivery_order).permit(
          :delivery_number,
          :customer_name,
          :customer_phone,
          :delivery_address,
          :notes,
          items: [:id, :inventory_id, :requested_quantity, :notes]
        )
      end

      def delivery_order_attributes
        delivery_order_params.except(:items)
      end

      def build_delivery_items(order)
        Array(delivery_order_params[:items]).each do |payload|
          inventory = Inventory.finished_goods.active.find(payload[:inventory_id])

          order.delivery_items.create!(
            inventory: inventory,
            item: inventory.item,
            unit: inventory.item.unit,
            location: inventory.location,
            requested_quantity: payload[:requested_quantity],
            lot_number: inventory.lot_number,
            expiry_date: inventory.expiry_date,
            notes: payload[:notes]
          )
        end
      end

      def serialize_delivery_order(order, include_items: false)
        payload = order.as_json(only: [
          :id,
          :delivery_number,
          :customer_name,
          :customer_phone,
          :delivery_address,
          :status,
          :reserved_at,
          :shipped_at,
          :notes,
          :created_at,
          :updated_at
        ]).merge(total_items: order.delivery_items.size)

        payload[:items] = order.delivery_items.ordered.map { |item| serialize_delivery_item(item) } if include_items
        payload
      end

      def serialize_delivery_item(item)
        item.as_json(only: [
          :id,
          :delivery_order_id,
          :item_id,
          :unit_id,
          :inventory_id,
          :location_id,
          :requested_quantity,
          :reserved_quantity,
          :shipped_quantity,
          :lot_number,
          :expiry_date,
          :status,
          :notes,
          :created_at,
          :updated_at
        ]).merge(
          item: item.item&.as_json(only: [:id, :sku, :name, :item_type]),
          unit: item.unit&.as_json(only: [:id, :name, :code]),
          inventory_available_quantity: item.inventory&.available_quantity,
          location: item.location&.as_json(only: [:id, :code, :name]).merge(full_code: item.location&.full_code)
        )
      end
    end
  end
end
