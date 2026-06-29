module Api
  module V1
    class HealthController < ApplicationController
      def show
        render json: {
          status: "ok",
          message: "FactoryFlow WMS API connected",
          timestamp: Time.current.iso8601
        }
      end
    end
  end
end
