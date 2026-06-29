module Api
  module V1
    class ProductionBatchesController < ApplicationController
      def index
        batches = ProductionBatch.includes(
          :recipe,
          :finished_good,
          :material_issue,
          production_request: [:finished_good],
          production_batch_materials: [:item, :unit]
        ).ordered
        batches = batches.where(status: params[:status]) if params[:status].present?
        batches = batches.where(production_request_id: params[:production_request_id]) if params[:production_request_id].present?

        if params[:q].present?
          query = "%#{params[:q]}%"
          batches = batches.joins(:finished_good, :production_request).where(
            "production_batches.batch_number ILIKE :query OR production_requests.request_number ILIKE :query OR items.sku ILIKE :query OR items.name ILIKE :query",
            query: query
          )
        end

        render json: { data: batches.map { |batch| serialize_production_batch(batch, include_materials: true) } }
      end

      def show
        render json: { data: serialize_production_batch(production_batch, include_materials: true) }
      end

      def start
        production_batch.start!
        render json: { data: serialize_production_batch(production_batch.reload, include_materials: true) }
      rescue ActiveRecord::RecordInvalid => error
        render_validation_error(error.record)
      end

      def cancel
        production_batch.cancel!
        render json: { data: serialize_production_batch(production_batch.reload, include_materials: true) }
      rescue ActiveRecord::RecordInvalid => error
        render_validation_error(error.record)
      end

      private

      def production_batch
        @production_batch ||= ProductionBatch.includes(
          :recipe,
          :finished_good,
          :material_issue,
          production_request: [:finished_good],
          production_batch_materials: [:item, :unit]
        ).find(params[:id])
      end

      def serialize_production_batch(batch, include_materials: false)
        payload = batch.as_json(only: [
          :id,
          :batch_number,
          :production_request_id,
          :material_issue_id,
          :recipe_id,
          :finished_good_id,
          :target_quantity,
          :actual_output_quantity,
          :rejected_quantity,
          :status,
          :start_date,
          :end_date,
          :notes,
          :created_at,
          :updated_at
        ]).merge(
          production_request: batch.production_request&.as_json(only: [:id, :request_number, :status, :target_quantity]),
          material_issue: batch.material_issue&.as_json(only: [:id, :issue_number, :status, :issued_at]),
          recipe: batch.recipe&.as_json(only: [:id, :name, :version, :output_quantity]),
          finished_good: batch.finished_good&.as_json(only: [:id, :sku, :name, :item_type]).merge(
            unit: batch.finished_good&.unit&.as_json(only: [:id, :name, :code])
          )
        )

        if include_materials
          payload[:materials] = batch.production_batch_materials.ordered.map { |material| serialize_batch_material(material) }
        end

        payload
      end

      def serialize_batch_material(material)
        material.as_json(only: [
          :id,
          :production_batch_id,
          :material_issue_item_id,
          :item_id,
          :unit_id,
          :quantity_used,
          :lot_number,
          :expiry_date,
          :notes,
          :created_at,
          :updated_at
        ]).merge(
          item: material.item&.as_json(only: [:id, :sku, :name, :item_type]),
          unit: material.unit&.as_json(only: [:id, :name, :code])
        )
      end
    end
  end
end
