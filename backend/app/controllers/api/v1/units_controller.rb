module Api
  module V1
    class UnitsController < ApplicationController
      def index
        units = Unit.ordered
        units = units.where(status: params[:status]) if params[:status].present?
        units = units.where("name ILIKE :query OR code ILIKE :query", query: "%#{params[:q]}%") if params[:q].present?

        render json: { data: units.map { |unit| serialize_unit(unit) } }
      end

      def show
        render json: { data: serialize_unit(unit) }
      end

      def create
        new_unit = Unit.new(unit_params)

        if new_unit.save
          render json: { data: serialize_unit(new_unit) }, status: :created
        else
          render_validation_error(new_unit)
        end
      end

      def update
        if unit.update(unit_params)
          render json: { data: serialize_unit(unit) }
        else
          render_validation_error(unit)
        end
      end

      def destroy
        if unit.destroy
          head :no_content
        else
          render_validation_error(unit)
        end
      end

      private

      def unit
        @unit ||= Unit.find(params[:id])
      end

      def unit_params
        params.require(:unit).permit(:name, :code, :description, :status)
      end

      def serialize_unit(unit)
        unit.as_json(only: [:id, :name, :code, :description, :status, :created_at, :updated_at])
      end
    end
  end
end
