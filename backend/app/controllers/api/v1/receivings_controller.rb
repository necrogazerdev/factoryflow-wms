module Api
  module V1
    class ReceivingsController < ApplicationController
      def index
        receivings = Receiving.includes(:supplier, receiving_items: [:item, :unit]).ordered
        receivings = receivings.where(status: params[:status]) if params[:status].present?
        receivings = receivings.where(supplier_id: params[:supplier_id]) if params[:supplier_id].present?

        if params[:q].present?
          query = "%#{params[:q]}%"
          receivings = receivings.joins(:supplier).where(
            "receivings.receiving_number ILIKE :query OR suppliers.name ILIKE :query OR suppliers.code ILIKE :query",
            query: query
          )
        end

        render json: { data: receivings.map { |receiving| serialize_receiving(receiving, include_items: true) } }
      end

      def show
        render json: { data: serialize_receiving(receiving, include_items: true) }
      end

      def create
        new_receiving = nil

        Receiving.transaction do
          new_receiving = Receiving.create!(receiving_attributes)
          build_receiving_items(new_receiving)
        end

        render json: { data: serialize_receiving(new_receiving.reload, include_items: true) }, status: :created
      rescue ActiveRecord::RecordInvalid => error
        render_validation_error(error.record)
      end

      def update
        if receiving.update(receiving_attributes)
          render json: { data: serialize_receiving(receiving.reload, include_items: true) }
        else
          render_validation_error(receiving)
        end
      end

      def destroy
        if receiving.destroy
          head :no_content
        else
          render_validation_error(receiving)
        end
      end

      def submit
        if receiving.submit_to_qc!
          render json: { data: serialize_receiving(receiving.reload, include_items: true) }
        else
          render json: { error: "Receiving cannot be submitted to QC." }, status: :unprocessable_entity
        end
      rescue ActiveRecord::RecordInvalid => error
        render_validation_error(error.record)
      end

      def cancel
        if receiving.update(status: "cancelled")
          render json: { data: serialize_receiving(receiving.reload, include_items: true) }
        else
          render_validation_error(receiving)
        end
      end

      private

      def receiving
        @receiving ||= Receiving.includes(:supplier, receiving_items: [:item, :unit]).find(params[:id])
      end

      def receiving_params
        params.require(:receiving).permit(
          :receiving_number,
          :supplier_id,
          :received_date,
          :status,
          :remarks,
          items: [
            :id,
            :item_id,
            :unit_id,
            :expected_quantity,
            :received_quantity,
            :lot_number,
            :expiry_date
          ]
        )
      end

      def receiving_attributes
        receiving_params.except(:items).tap do |attributes|
          attributes[:status] = "draft" if attributes[:status].blank?
        end
      end

      def build_receiving_items(receiving_record)
        Array(receiving_params[:items]).each do |item_payload|
          item = Item.find(item_payload[:item_id])
          receiving_record.receiving_items.create!(
            item: item,
            unit_id: item_payload[:unit_id].presence || item.unit_id,
            expected_quantity: item_payload[:expected_quantity],
            received_quantity: item_payload[:received_quantity],
            lot_number: item_payload[:lot_number],
            expiry_date: item_payload[:expiry_date],
            qc_status: "pending"
          )
        end
      end

      def serialize_receiving(receiving_record, include_items: false)
        payload = receiving_record.as_json(only: [:id, :receiving_number, :supplier_id, :received_date, :status, :remarks, :created_at, :updated_at]).merge(
          supplier: receiving_record.supplier&.as_json(only: [:id, :name, :code]),
          total_items: receiving_record.receiving_items.size,
          total_received_quantity: receiving_record.receiving_items.sum(&:received_quantity),
          total_accepted_quantity: receiving_record.receiving_items.sum(&:accepted_quantity),
          total_rejected_quantity: receiving_record.receiving_items.sum(&:rejected_quantity),
          total_put_away_quantity: receiving_record.receiving_items.sum(&:put_away_quantity)
        )

        if include_items
          payload[:items] = receiving_record.receiving_items.sort_by { |item| item.item&.sku.to_s }.map do |receiving_item|
            serialize_receiving_item(receiving_item)
          end
        end

        payload
      end

      def serialize_receiving_item(receiving_item)
        receiving_item.as_json(only: [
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
          remaining_put_away_quantity: receiving_item.remaining_put_away_quantity,
          item: receiving_item.item&.as_json(only: [:id, :sku, :name, :item_type, :track_lot, :track_expiry]),
          unit: receiving_item.unit&.as_json(only: [:id, :name, :code])
        )
      end
    end
  end
end
