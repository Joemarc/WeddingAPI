# frozen_string_literal: true

module Api
  module V1
    class SessionsController < Devise::SessionsController
      respond_to :json

      private

      def respond_with(resource, _opts = {})
        render json: {
          user: UserSerializer.new(resource).as_json,
          message: "Logged in successfully."
        }, status: :ok
      end

      def respond_to_on_destroy
        if current_user
          render json: { message: "Logged out successfully." }, status: :ok
        else
          render json: { message: "Could not find an active session." }, status: :unauthorized
        end
      end
    end
  end
end
