# frozen_string_literal: true

module Api
  module V1
    class WebsiteController < BaseController
      skip_before_action :authenticate_user!, only: [:preview_public]
      before_action :set_site, except: [:preview_public]

      # POST /api/v1/sites/:site_id/website/generate
      # Generate the full website with AI
      def generate
        authorize @site, :update?

        GenerateWebsiteJob.perform_later(
          site_id: @site.id,
          user_id: current_user.id,
          options: generation_options
        )

        render json: {
          status: "processing",
          message: "Website generation started. Listen to WebSocket for updates.",
          channel: "site_generation_#{@site.id}"
        }, status: :accepted
      end

      # POST /api/v1/sites/:site_id/website/generate-sync
      # Generate website synchronously (without streaming)
      def generate_sync
        authorize @site, :update?

        builder = WebsiteBuilderService.new(@site)
        result = builder.generate(generation_options)

        save_generated_website(result)

        render json: {
          status: "complete",
          generated_by: result[:generated_by],
          html: result[:html],
          css: result[:css],
          full_page: result[:full_page]
        }
      rescue Ai::BaseProvider::Error => e
        render json: { error: e.message }, status: :service_unavailable
      end

      # POST /api/v1/sites/:site_id/website/generate-section
      # Generate a single section
      def generate_section
        authorize @site, :update?

        section = params[:section]

        unless Ai::Generators::WebsiteGenerator::SECTIONS.include?(section)
          return render json: { error: "Invalid section: #{section}" }, status: :bad_request
        end

        builder = WebsiteBuilderService.new(@site)
        result = builder.generate_section(section, generation_options)

        render json: {
          section: section,
          html: result[:html],
          css: result[:css]
        }
      rescue Ai::BaseProvider::Error => e
        render json: { error: e.message }, status: :service_unavailable
      end

      # POST /api/v1/sites/:site_id/website/regenerate-section
      # Regenerate a section with AI instructions
      def regenerate_section
        authorize @site, :update?

        section = params[:section]
        instructions = params[:instructions]

        GenerateSectionJob.perform_later(
          site_id: @site.id,
          user_id: current_user.id,
          section: section,
          instructions: instructions,
          options: generation_options
        )

        render json: {
          status: "processing",
          section: section,
          message: "Section regeneration started."
        }, status: :accepted
      end

      # GET /api/v1/sites/:site_id/website/preview
      # Get current website preview (authenticated)
      def preview
        authorize @site, :show?

        render json: {
          site: site_data,
          website: {
            html: @site.generated_html,
            css: @site.generated_css,
            full_page: @site.generated_full_page,
            generated_at: @site.website_generated_at,
            generated_by: @site.website_generated_by
          }
        }
      end

      # GET /api/v1/websites/:slug/preview
      # Public website preview by slug
      def preview_public
        @site = Site.published.find_by!(slug: params[:slug])

        if @site.password_protected? && !session_authorized?(@site)
          render json: { password_required: true }, status: :unauthorized
          return
        end

        if @site.generated_full_page.present?
          render html: @site.generated_full_page.html_safe
        else
          builder = WebsiteBuilderService.new(@site)
          result = builder.generate(use_ai: false)
          render html: result[:full_page].html_safe
        end
      end

      # GET /api/v1/sites/:site_id/website/download
      # Download website as HTML file
      def download
        authorize @site, :show?

        builder = WebsiteBuilderService.new(@site)

        full_page = if @site.generated_full_page.present?
                      @site.generated_full_page
                    else
                      result = builder.generate(use_ai: false)
                      result[:full_page]
                    end

        send_data full_page,
                  filename: "#{@site.slug}-website.html",
                  type: "text/html"
      end

      # GET /api/v1/sites/:site_id/website/sections
      # List available sections
      def sections
        authorize @site, :show?

        render json: {
          available_sections: Ai::Generators::WebsiteGenerator::SECTIONS,
          site_sections: detect_site_sections
        }
      end

      private

      def set_site
        @site = Site.find(params[:site_id])
      end

      def generation_options
        params.permit(
          :use_ai,
          :style,
          :primary_color,
          :secondary_color,
          :accent_color,
          :heading_font,
          :body_font,
          :additional_instructions,
          sections: []
        ).to_h.symbolize_keys
      end

      def site_data
        {
          id: @site.id,
          slug: @site.slug,
          couple_names: @site.couple_names,
          wedding_date: @site.wedding_date,
          story: @site.story,
          message: @site.message,
          colors: @site.custom_colors,
          fonts: @site.custom_fonts,
          template: @site.template&.name
        }
      end

      def save_generated_website(result)
        @site.update!(
          generated_html: result[:html],
          generated_css: result[:css],
          generated_full_page: result[:full_page],
          website_generated_at: Time.current,
          website_generated_by: result[:generated_by].to_s
        )
      end

      def detect_site_sections
        sections = []
        sections << "hero"
        sections << "story" if @site.story.present?
        sections << "message" if @site.message.present?
        sections << "events" if @site.events.any?
        sections << "location" if @site.locations.any?
        sections << "gallery" if @site.gallery_images.any?
        sections << "rsvp"
        sections << "faq" if @site.faqs.any?
        sections << "footer"
        sections
      end

      def session_authorized?(site)
        session["site_#{site.id}_authorized"] == true
      end
    end
  end
end
