module Api
  module V1
    class SuppliersController < ApplicationController
      def index
        suppliers = Supplier.ordered
        suppliers = suppliers.where(status: params[:status]) if params[:status].present?
        suppliers = suppliers.where(
          "name ILIKE :query OR code ILIKE :query OR contact_person ILIKE :query OR email ILIKE :query",
          query: "%#{params[:q]}%"
        ) if params[:q].present?

        render json: { data: suppliers.map { |supplier| serialize_supplier(supplier) } }
      end

      def show
        render json: { data: serialize_supplier(supplier) }
      end

      def create
        new_supplier = Supplier.new(supplier_params)

        if new_supplier.save
          render json: { data: serialize_supplier(new_supplier) }, status: :created
        else
          render_validation_error(new_supplier)
        end
      end

      def update
        if supplier.update(supplier_params)
          render json: { data: serialize_supplier(supplier) }
        else
          render_validation_error(supplier)
        end
      end

      def destroy
        if supplier.destroy
          head :no_content
        else
          render_validation_error(supplier)
        end
      end

      private

      def supplier
        @supplier ||= Supplier.find(params[:id])
      end

      def supplier_params
        params.require(:supplier).permit(:name, :code, :contact_person, :phone, :email, :address, :status)
      end

      def serialize_supplier(supplier)
        supplier.as_json(only: [:id, :name, :code, :contact_person, :phone, :email, :address, :status, :created_at, :updated_at])
      end
    end
  end
end
