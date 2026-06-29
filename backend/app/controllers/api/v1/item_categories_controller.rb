module Api
  module V1
    class ItemCategoriesController < ApplicationController
      def index
        categories = ItemCategory.ordered
        categories = categories.where(status: params[:status]) if params[:status].present?
        categories = categories.where("name ILIKE :query OR code ILIKE :query", query: "%#{params[:q]}%") if params[:q].present?

        render json: { data: categories.map { |category| serialize_category(category) } }
      end

      def show
        render json: { data: serialize_category(category) }
      end

      def create
        new_category = ItemCategory.new(category_params)

        if new_category.save
          render json: { data: serialize_category(new_category) }, status: :created
        else
          render_validation_error(new_category)
        end
      end

      def update
        if category.update(category_params)
          render json: { data: serialize_category(category) }
        else
          render_validation_error(category)
        end
      end

      def destroy
        if category.destroy
          head :no_content
        else
          render_validation_error(category)
        end
      end

      private

      def category
        @category ||= ItemCategory.find(params[:id])
      end

      def category_params
        params.require(:item_category).permit(:name, :code, :description, :status)
      end

      def serialize_category(category)
        category.as_json(only: [:id, :name, :code, :description, :status, :created_at, :updated_at])
      end
    end
  end
end
