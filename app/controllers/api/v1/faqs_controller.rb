# frozen_string_literal: true

module Api
  module V1
    class FaqsController < BaseController
      before_action :set_site, only: [ :index, :create ]
      before_action :set_faq, only: [ :show, :update, :destroy ]

      # GET /api/v1/sites/:site_id/faqs
      def index
        authorize @site, :show?
        @faqs = @site.faqs.ordered
        render json: @faqs
      end

      # GET /api/v1/faqs/:id
      def show
        authorize @faq.site, :show?
        render json: @faq
      end

      # POST /api/v1/sites/:site_id/faqs
      def create
        authorize @site, :update?
        @faq = @site.faqs.build(faq_params)

        if @faq.save
          render json: @faq, status: :created
        else
          render json: { errors: @faq.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # PUT /api/v1/faqs/:id
      def update
        authorize @faq.site, :update?

        if @faq.update(faq_params)
          render json: @faq
        else
          render json: { errors: @faq.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # DELETE /api/v1/faqs/:id
      def destroy
        authorize @faq.site, :update?
        @faq.destroy
        head :no_content
      end

      private

      def set_site
        @site = Site.find(params[:site_id])
      end

      def set_faq
        @faq = Faq.find(params[:id])
      end

      def faq_params
        params.require(:faq).permit(:question, :answer, :position)
      end
    end
  end
end
