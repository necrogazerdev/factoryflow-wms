module Api
  module V1
    class LocationsController < ApplicationController
      def index
        locations = Location.includes(:warehouse).ordered
        locations = locations.where(status: params[:status]) if params[:status].present?
        locations = locations.where(warehouse_id: params[:warehouse_id]) if params[:warehouse_id].present?
        locations = locations.where("locations.name ILIKE :query OR locations.code ILIKE :query OR locations.zone ILIKE :query", query: "%#{params[:q]}%") if params[:q].present?

        render json: { data: locations.map { |location| serialize_location(location) } }
      end

      def show
        render json: { data: serialize_location(location) }
      end

      def create
        new_location = Location.new(location_params)

        if new_location.save
          render json: { data: serialize_location(new_location) }, status: :created
        else
          render_validation_error(new_location)
        end
      end

      def update
        if location.update(location_params)
          render json: { data: serialize_location(location) }
        else
          render_validation_error(location)
        end
      end

      def destroy
        if location.destroy
          head :no_content
        else
          render_validation_error(location)
        end
      end

      private

      def location
        @location ||= Location.includes(:warehouse).find(params[:id])
      end

      def location_params
        params.require(:location).permit(:warehouse_id, :name, :code, :zone, :rack, :bin, :status)
      end

      def serialize_location(location)
        location.as_json(only: [:id, :warehouse_id, :name, :code, :zone, :rack, :bin, :status, :created_at, :updated_at]).merge(
          full_code: location.full_code,
          warehouse: location.warehouse&.as_json(only: [:id, :name, :code])
        )
      end
    end
  end
end
