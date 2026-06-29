module Api
  module V1
    class FinishedGoodsReceiptsController < ApplicationController
      def index
        receipts = FinishedGoodsReceipt.includes(:production_batch, :finished_good, :unit).ordered
        receipts = receipts.where(status: params[:status]) if params[:status].present?
        receipts = receipts.where(production_batch_id: params[:production_batch_id]) if params[:production_batch_id].present?

        if params[:q].present?
          query = "%#{params[:q]}%"
          receipts = receipts.joins(:finished_good, :production_batch).where(
            "finished_goods_receipts.receipt_number ILIKE :query OR finished_goods_receipts.lot_number ILIKE :query OR production_batches.batch_number ILIKE :query OR items.sku ILIKE :query OR items.name ILIKE :query",
            query: query
          )
        end

        render json: { data: receipts.map { |receipt| serialize_receipt(receipt) } }
      end

      def show
        render json: { data: serialize_receipt(finished_goods_receipt) }
      end

      def final_qc
        location = Location.find(final_qc_params[:location_id]) if final_qc_params[:location_id].present?
        finished_goods_receipt.apply_final_qc!(
          passed_quantity: final_qc_params[:passed_quantity],
          rejected_quantity: final_qc_params[:rejected_quantity],
          location: location,
          notes: final_qc_params[:notes]
        )

        render json: { data: serialize_receipt(finished_goods_receipt.reload) }
      rescue ActiveRecord::RecordInvalid => error
        render_validation_error(error.record)
      end

      def cancel
        if finished_goods_receipt.status != "qc_pending"
          finished_goods_receipt.errors.add(:base, "Only QC pending receipt can be cancelled")
          return render_validation_error(finished_goods_receipt)
        end

        finished_goods_receipt.update!(status: "cancelled")
        render json: { data: serialize_receipt(finished_goods_receipt.reload) }
      end

      private

      def finished_goods_receipt
        @finished_goods_receipt ||= FinishedGoodsReceipt.includes(:production_batch, :finished_good, :unit).find(params[:id])
      end

      def final_qc_params
        params.require(:final_qc).permit(:passed_quantity, :rejected_quantity, :location_id, :notes)
      end

      def serialize_receipt(receipt)
        receipt.as_json(only: [
          :id,
          :receipt_number,
          :production_batch_id,
          :finished_good_id,
          :unit_id,
          :target_quantity,
          :actual_quantity,
          :production_rejected_quantity,
          :qc_passed_quantity,
          :qc_rejected_quantity,
          :status,
          :lot_number,
          :expiry_date,
          :received_at,
          :qc_completed_at,
          :notes,
          :created_at,
          :updated_at
        ]).merge(
          production_batch: receipt.production_batch&.as_json(only: [:id, :batch_number, :status, :target_quantity, :actual_output_quantity]),
          finished_good: receipt.finished_good&.as_json(only: [:id, :sku, :name, :item_type]).merge(
            unit: receipt.finished_good&.unit&.as_json(only: [:id, :name, :code])
          ),
          unit: receipt.unit&.as_json(only: [:id, :name, :code])
        )
      end
    end
  end
end
