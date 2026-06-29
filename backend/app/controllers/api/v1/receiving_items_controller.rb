module Api
  module V1
    class ReceivingItemsController < ApplicationController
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
          :lot_number,
          :expiry_date,
          :qc_status,
          :rejection_note,
          :qc_checked_at,
          :created_at,
          :updated_at
        ]).merge(
          receiving: record.receiving&.as_json(only: [:id, :receiving_number, :received_date, :status, :supplier_id]),
          item: record.item&.as_json(only: [:id, :sku, :name, :item_type, :track_lot, :track_expiry]),
          unit: record.unit&.as_json(only: [:id, :name, :code])
        )
      end
    end
  end
end
