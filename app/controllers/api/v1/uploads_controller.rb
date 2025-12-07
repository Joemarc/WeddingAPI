# frozen_string_literal: true

module Api
  module V1
    class UploadsController < BaseController
      # POST /api/v1/uploads/image
      def create
        unless params[:file].present?
          render json: { error: "File is required" }, status: :bad_request
          return
        end

        # For now, return a placeholder URL
        # In production, this would upload to S3/R2 and return the actual URL
        # TODO: Implement actual file upload to S3/Cloudflare R2

        render json: {
          url: "https://placeholder.com/uploads/#{SecureRandom.uuid}",
          message: "File uploaded successfully"
        }, status: :created
      end

      # DELETE /api/v1/uploads/:id
      def destroy
        # TODO: Implement actual file deletion from S3/Cloudflare R2
        head :no_content
      end
    end
  end
end
