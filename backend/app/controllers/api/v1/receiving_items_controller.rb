module Api
  module V1
    class ReceivingItemsController < ApplicationController
      def index
        items = ReceivingItem.includes(:receiving, :item, :unit).ordered
        items = items.where(receiving_id: params[:receiving_id]) if params[:receiving_id].present?
        items = items.where(qc_status: params[:qc_status]) if params[:qc_status].present?
        items = items.where(put_away_status: params[:put_away_status]) if params[:put_away_status].present?

        render json: { data: items.map { |record| serialize_receiving_item(record) } }
      end

      def put_away_queue
        items = ReceivingItem.includes(receiving: :supplier, item: :unit, unit: {}, quality_checks: {})
                             .put_away_queue
                             .order(:expiry_date, :created_at)

        render json: { data: items.map { |record| serialize_receiving_item(record) } }
      end

      def show
        render json: { data: serialize_receiving_item(receiving_item) }
      end

      def create
        item = Item.find(receiving_item_params[:item_id])
        new_item = ReceivingItem.new(receiving_item_params.merge(unit_id: receiving_item_params[:unit_id].presence || item.unit_id))

        if new_item.save
          render json: { data: serialize_receiving_item(new_item.reload) }, status: :created
        else
          render_validation_error(new_item)
        end
      end

      def update
        if receiving_item.update(receiving_item_params)
          render json: { data: serialize_receiving_item(receiving_item.reload) }
        else
          render_validation_error(receiving_item)
        end
      end

      def destroy
        if receiving_item.destroy
          head :no_content
        else
          render_validation_error(receiving_item)
        end
      end

      def incoming_qc
        receiving_item.apply_incoming_qc!(
          accepted_quantity: qc_params[:accepted_quantity],
          rejected_quantity: qc_params[:rejected_quantity],
          notes: qc_params[:notes]
        )

        render json: { data: serialize_receiving_item(receiving_item.reload) }
      rescue ActiveRecord::RecordInvalid => error
        render_validation_error(error.record)
      end

      def put_away
        receiving_item.put_away!(
          location_id: put_away_params[:location_id],
          quantity: put_away_params[:quantity],
          notes: put_away_params[:notes]
        )

        render json: { data: serialize_receiving_item(receiving_item.reload) }
      rescue ActiveRecord::RecordInvalid => error
        render_validation_error(error.record)
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Destination location not found." }, status: :not_found
      end

      private

      def receiving_item
        @receiving_item ||= ReceivingItem.includes(:receiving, :item, :unit, :quality_checks).find(params[:id])
      end

      def receiving_item_params
        params.require(:receiving_item).permit(
          :receiving_id,
          :item_id,
          :unit_id,
          :expected_quantity,
          :received_quantity,
          :lot_number,
          :expiry_date
        )
      end

      def qc_params
        params.require(:quality_check).permit(:accepted_quantity, :rejected_quantity, :notes)
      end

      def put_away_params
        params.require(:put_away).permit(:location_id, :quantity, :notes)
      end

      def serialize_receiving_item(record)
        record.as_json(only: [
          :id,
          :receiving_id,
          :item_id,
          :unit_id,
          :expected_quantity,
          :received_quantity,
          :accepted_quantity,
          :rejected_quantity,
          :put_away_quantity,
          :put_away_status,
          :put_away_completed_at,
          :lot_number,
          :expiry_date,
          :qc_status,
          :rejection_note,
          :qc_checked_at,
          :created_at,
          :updated_at
        ]).merge(
          remaining_put_away_quantity: record.remaining_put_away_quantity,
          receiving: record.receiving&.as_json(only: [:id, :receiving_number, :received_date, :status, :supplier_id]).merge(
            supplier: record.receiving&.supplier&.as_json(only: [:id, :name, :code])
          ),
          item: record.item&.as_json(only: [:id, :sku, :name, :item_type, :track_lot, :track_expiry]),
          unit: record.unit&.as_json(only: [:id, :name, :code])
        )
      end
    end
  end
end
