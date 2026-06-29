module Api
  module V1
    class QualityChecksController < ApplicationController
      def index
        checks = QualityCheck.includes(:receiving, :receiving_item, :item).ordered
        checks = checks.where(qc_type: params[:qc_type]) if params[:qc_type].present?
        checks = checks.where(result: params[:result]) if params[:result].present?
        checks = checks.where(receiving_id: params[:receiving_id]) if params[:receiving_id].present?

        render json: { data: checks.map { |check| serialize_quality_check(check) } }
      end

      def show
        render json: { data: serialize_quality_check(quality_check) }
      end

      private

      def quality_check
        @quality_check ||= QualityCheck.includes(:receiving, :receiving_item, :item).find(params[:id])
      end

      def serialize_quality_check(check)
        check.as_json(only: [
          :id,
          :qc_number,
          :qc_type,
          :result,
          :receiving_id,
          :receiving_item_id,
          :item_id,
          :quantity_checked,
          :quantity_passed,
          :quantity_rejected,
          :notes,
          :checked_at,
          :created_at,
          :updated_at
        ]).merge(
          receiving: check.receiving&.as_json(only: [:id, :receiving_number, :status]),
          item: check.item&.as_json(only: [:id, :sku, :name])
        )
      end
    end
  end
end
