module Api
  module V1
    class RecipesController < ApplicationController
      def index
        recipes = Recipe.includes(:finished_good, recipe_materials: [:material_item, :unit]).ordered
        recipes = recipes.where(status: params[:status]) if params[:status].present?
        recipes = recipes.where(finished_good_id: params[:finished_good_id]) if params[:finished_good_id].present?

        if params[:q].present?
          query = "%#{params[:q]}%"
          recipes = recipes.joins(:finished_good).where(
            "recipes.name ILIKE :query OR recipes.version ILIKE :query OR items.sku ILIKE :query OR items.name ILIKE :query",
            query: query
          )
        end

        render json: { data: recipes.map { |recipe| serialize_recipe(recipe, include_materials: true) } }
      end

      def show
        render json: { data: serialize_recipe(recipe, include_materials: true) }
      end

      def create
        new_recipe = nil

        Recipe.transaction do
          new_recipe = Recipe.create!(recipe_attributes)
          build_recipe_materials(new_recipe)
        end

        render json: { data: serialize_recipe(new_recipe.reload, include_materials: true) }, status: :created
      rescue ActiveRecord::RecordInvalid => error
        render_validation_error(error.record)
      end

      def update
        Recipe.transaction do
          recipe.update!(recipe_attributes)
          if recipe_params.key?(:materials)
            recipe.recipe_materials.destroy_all
            build_recipe_materials(recipe)
          end
        end

        render json: { data: serialize_recipe(recipe.reload, include_materials: true) }
      rescue ActiveRecord::RecordInvalid => error
        render_validation_error(error.record)
      end

      def destroy
        if recipe.destroy
          head :no_content
        else
          render_validation_error(recipe)
        end
      end

      private

      def recipe
        @recipe ||= Recipe.includes(:finished_good, recipe_materials: [:material_item, :unit]).find(params[:id])
      end

      def recipe_params
        params.require(:recipe).permit(
          :finished_good_id,
          :name,
          :version,
          :output_quantity,
          :status,
          :notes,
          materials: [
            :id,
            :material_item_id,
            :unit_id,
            :quantity,
            :material_role,
            :notes
          ]
        )
      end

      def recipe_attributes
        recipe_params.except(:materials).tap do |attributes|
          attributes[:status] = "active" if attributes[:status].blank?
          attributes[:version] = "v1" if attributes[:version].blank?
          attributes[:output_quantity] = 1 if attributes[:output_quantity].blank?
        end
      end

      def build_recipe_materials(recipe_record)
        Array(recipe_params[:materials]).each do |material_payload|
          material_item = Item.find(material_payload[:material_item_id])
          recipe_record.recipe_materials.create!(
            material_item: material_item,
            unit_id: material_payload[:unit_id].presence || material_item.unit_id,
            quantity: material_payload[:quantity],
            material_role: material_payload[:material_role].presence || "main_ingredient",
            notes: material_payload[:notes]
          )
        end
      end

      def serialize_recipe(recipe_record, include_materials: false)
        payload = recipe_record.as_json(only: [
          :id,
          :finished_good_id,
          :name,
          :version,
          :output_quantity,
          :status,
          :notes,
          :created_at,
          :updated_at
        ]).merge(
          material_count: recipe_record.recipe_materials.size,
          finished_good: recipe_record.finished_good&.as_json(only: [:id, :sku, :name, :item_type]).merge(
            unit: recipe_record.finished_good&.unit&.as_json(only: [:id, :name, :code])
          )
        )

        if include_materials
          payload[:materials] = recipe_record.recipe_materials.sort_by { |material| material.material_item&.sku.to_s }.map do |material|
            serialize_recipe_material(material)
          end
        end

        payload
      end

      def serialize_recipe_material(material)
        material.as_json(only: [
          :id,
          :recipe_id,
          :material_item_id,
          :unit_id,
          :quantity,
          :material_role,
          :notes,
          :created_at,
          :updated_at
        ]).merge(
          material_item: material.material_item&.as_json(only: [:id, :sku, :name, :item_type]),
          unit: material.unit&.as_json(only: [:id, :name, :code])
        )
      end
    end
  end
end
