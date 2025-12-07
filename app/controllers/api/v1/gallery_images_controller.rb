# frozen_string_literal: true

module Api
  module V1
    class GalleryImagesController < BaseController
      before_action :set_site, only: [ :index, :create ]
      before_action :set_image, only: [ :show, :update, :destroy ]
      before_action :check_gallery_access, only: [ :create ]

      # GET /api/v1/sites/:site_id/gallery
      def index
        authorize @site, :show?
        @images = @site.gallery_images.ordered
        render json: @images
      end

      # GET /api/v1/gallery/:id
      def show
        authorize @image.site, :show?
        render json: @image
      end

      # POST /api/v1/sites/:site_id/gallery
      def create
        authorize @site, :update?
        @image = @site.gallery_images.build(image_params)

        if @image.save
          render json: @image, status: :created
        else
          render json: { errors: @image.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # PUT /api/v1/gallery/:id
      def update
        authorize @image.site, :update?

        if @image.update(image_params)
          render json: @image
        else
          render json: { errors: @image.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # DELETE /api/v1/gallery/:id
      def destroy
        authorize @image.site, :update?
        @image.destroy
        head :no_content
      end

      private

      def set_site
        @site = Site.find(params[:site_id])
      end

      def set_image
        @image = GalleryImage.find(params[:id])
      end

      def image_params
        params.require(:gallery_image).permit(:url, :caption, :position)
      end

      def check_gallery_access
        return if current_user.can_use_gallery || current_user.admin?

        render json: {
          error: "La galerie photos n'est pas disponible avec votre plan",
          code: "gallery_not_available",
          upgrade_required: true,
          current_plan: current_user.plan
        }, status: :forbidden
      end
    end
  end
end
