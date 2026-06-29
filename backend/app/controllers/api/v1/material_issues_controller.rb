module Api
  module V1
    class MaterialIssuesController < ApplicationController
      def index
        issues = MaterialIssue.includes(
          production_request: [:finished_good, :recipe],
          material_issue_items: [:item, :unit, :source_location, inventory: :location]
        ).ordered
        issues = issues.where(status: params[:status]) if params[:status].present?
        issues = issues.where(production_request_id: params[:production_request_id]) if params[:production_request_id].present?

        if params[:q].present?
          query = "%#{params[:q]}%"
          issues = issues.joins(production_request: :finished_good).where(
            "material_issues.issue_number ILIKE :query OR production_requests.request_number ILIKE :query OR items.sku ILIKE :query OR items.name ILIKE :query",
            query: query
          )
        end

        render json: { data: issues.map { |issue| serialize_material_issue(issue, include_items: true) } }
      end

      def show
        render json: { data: serialize_material_issue(material_issue, include_items: true) }
      end

      def create
        issue = MaterialIssue.find_or_initialize_by(
          production_request_id: material_issue_params[:production_request_id],
          status: "draft"
        )
        issue.notes = material_issue_params[:notes]
        issue.save! if issue.new_record? || issue.changed?
        issue.prepare_items!

        render json: { data: serialize_material_issue(issue.reload, include_items: true) }, status: :created
      rescue ActiveRecord::RecordInvalid => error
        render_validation_error(error.record)
      end

      def issue
        batch = material_issue.issue!
        render json: {
          data: serialize_material_issue(material_issue.reload, include_items: true),
          production_batch: serialize_production_batch(batch.reload, include_materials: true)
        }
      rescue ActiveRecord::RecordInvalid => error
        render_validation_error(error.record)
      end

      def cancel
        material_issue.cancel!
        render json: { data: serialize_material_issue(material_issue.reload, include_items: true) }
      rescue ActiveRecord::RecordInvalid => error
        render_validation_error(error.record)
      end

      def issue_queue
        render json: { data: MaterialIssue.issue_queue.map { |request| serialize_production_request_queue(request) } }
      end

      private

      def material_issue
        @material_issue ||= MaterialIssue.includes(
          production_request: [:finished_good, :recipe],
          material_issue_items: [:item, :unit, :source_location, inventory: :location],
          production_batch: [:finished_good]
        ).find(params[:id])
      end

      def material_issue_params
        params.require(:material_issue).permit(:production_request_id, :notes)
      end

      def serialize_material_issue(issue, include_items: false)
        payload = issue.as_json(only: [
          :id,
          :issue_number,
          :production_request_id,
          :status,
          :issued_at,
          :notes,
          :created_at,
          :updated_at
        ]).merge(
          production_request: serialize_production_request_queue(issue.production_request),
          production_batch: issue.production_batch&.as_json(only: [:id, :batch_number, :status, :target_quantity])
        )

        if include_items
          payload[:items] = issue.material_issue_items.ordered.map { |item| serialize_material_issue_item(item) }
        end

        payload
      end

      def serialize_material_issue_item(issue_item)
        issue_item.as_json(only: [
          :id,
          :material_issue_id,
          :production_request_material_id,
          :item_id,
          :unit_id,
          :inventory_id,
          :source_location_id,
          :required_quantity,
          :issue_quantity,
          :lot_number,
          :expiry_date,
          :status,
          :notes,
          :created_at,
          :updated_at
        ]).merge(
          item: issue_item.item&.as_json(only: [:id, :sku, :name, :item_type]),
          unit: issue_item.unit&.as_json(only: [:id, :name, :code]),
          source_location: serialize_location(issue_item.source_location),
          inventory_available_quantity: issue_item.inventory&.available_quantity
        )
      end

      def serialize_production_request_queue(request)
        return nil if request.blank?

        request.as_json(only: [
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
          recipe: request.recipe&.as_json(only: [:id, :name, :version, :output_quantity]),
          finished_good: request.finished_good&.as_json(only: [:id, :sku, :name, :item_type]).merge(
            unit: request.finished_good&.unit&.as_json(only: [:id, :name, :code])
          ),
          total_materials: request.production_request_materials.size
        )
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
        ])

        if include_materials
          payload[:materials] = batch.production_batch_materials.ordered.map do |material|
            material.as_json(only: [:id, :item_id, :unit_id, :quantity_used, :lot_number, :expiry_date, :notes]).merge(
              item: material.item&.as_json(only: [:id, :sku, :name, :item_type]),
              unit: material.unit&.as_json(only: [:id, :name, :code])
            )
          end
        end

        payload
      end

      def serialize_location(location)
        return nil if location.blank?

        location.as_json(only: [:id, :code, :name]).merge(full_code: location.full_code)
      end
    end
  end
end
