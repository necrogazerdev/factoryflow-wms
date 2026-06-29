module Api
  module V1
    class ProductionRequestsController < ApplicationController
      def index
        requests = ProductionRequest.includes(:recipe, :finished_good, production_request_materials: [:item, :unit]).ordered
        requests = requests.where(status: params[:status]) if params[:status].present?
        requests = requests.where(recipe_id: params[:recipe_id]) if params[:recipe_id].present?
        requests = requests.where(finished_good_id: params[:finished_good_id]) if params[:finished_good_id].present?

        if params[:q].present?
          query = "%#{params[:q]}%"
          requests = requests.joins(:finished_good).where(
            "production_requests.request_number ILIKE :query OR items.sku ILIKE :query OR items.name ILIKE :query",
            query: query
          )
        end

        render json: { data: requests.map { |request| serialize_production_request(request, include_materials: true) } }
      end

      def show
        render json: { data: serialize_production_request(production_request, include_materials: true) }
      end

      def create
        new_request = ProductionRequest.create!(production_request_attributes)
        new_request.refresh_material_requirements!

        render json: { data: serialize_production_request(new_request.reload, include_materials: true) }, status: :created
      rescue ActiveRecord::RecordInvalid => error
        render_validation_error(error.record)
      end

      def update
        production_request.update!(production_request_attributes)
        production_request.refresh_material_requirements!

        render json: { data: serialize_production_request(production_request.reload, include_materials: true) }
      rescue ActiveRecord::RecordInvalid => error
        render_validation_error(error.record)
      end

      def destroy
        if production_request.destroy
          head :no_content
        else
          render_validation_error(production_request)
        end
      end

      def recalculate
        production_request.refresh_material_requirements!
        render json: { data: serialize_production_request(production_request.reload, include_materials: true) }
      rescue ActiveRecord::RecordInvalid => error
        render_validation_error(error.record)
      end

      def approve
        production_request.approve!
        render json: { data: serialize_production_request(production_request.reload, include_materials: true) }
      rescue ActiveRecord::RecordInvalid => error
        render_validation_error(error.record)
      end

      def cancel
        production_request.cancel!
        render json: { data: serialize_production_request(production_request.reload, include_materials: true) }
      end

      private

      def production_request
        @production_request ||= ProductionRequest.includes(:recipe, :finished_good, production_request_materials: [:item, :unit]).find(params[:id])
      end

      def production_request_params
        params.require(:production_request).permit(
          :request_number,
          :recipe_id,
          :target_quantity,
          :status,
          :requested_date,
          :planned_start_date,
          :notes
        )
      end

      def production_request_attributes
        production_request_params.tap do |attributes|
          attributes[:status] = "draft" if attributes[:status].blank?
          attributes[:requested_date] = Date.current if attributes[:requested_date].blank?
        end
      end

      def serialize_production_request(request, include_materials: false)
        payload = request.as_json(only: [
          :id,
          :request_number,
          :recipe_id,
          :finished_good_id,
          :target_quantity,
          :status,
          :requested_date,
          :planned_start_date,
          :notes,
          :created_at,
          :updated_at
        ]).merge(
          has_shortage: request.has_shortage?,
          total_materials: request.production_request_materials.size,
          total_shortage_items: request.production_request_materials.count { |material| material.shortage_quantity.to_d.positive? },
          recipe: request.recipe&.as_json(only: [:id, :name, :version, :output_quantity]),
          finished_good: request.finished_good&.as_json(only: [:id, :sku, :name, :item_type]).merge(
            unit: request.finished_good&.unit&.as_json(only: [:id, :name, :code])
          )
        )

        if include_materials
          payload[:materials] = request.production_request_materials.sort_by { |material| material.item&.sku.to_s }.map do |material|
            serialize_production_request_material(material)
          end
        end

        payload
      end

      def serialize_production_request_material(material)
        material.as_json(only: [
          :id,
          :production_request_id,
          :recipe_material_id,
          :item_id,
          :unit_id,
          :required_quantity,
          :available_quantity,
          :shortage_quantity,
          :status,
          :notes,
          :created_at,
          :updated_at
        ]).merge(
          item: material.item&.as_json(only: [:id, :sku, :name, :item_type]),
          unit: material.unit&.as_json(only: [:id, :name, :code]),
          recipe_material: material.recipe_material&.as_json(only: [:id, :quantity, :material_role])
        )
      end
    end
  end
end
