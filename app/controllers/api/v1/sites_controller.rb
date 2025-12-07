# frozen_string_literal: true

module Api
  module V1
    class SitesController < BaseController
      skip_before_action :authenticate_user!, only: [ :show_by_slug, :check_password ]

      before_action :set_site, only: [ :show, :update, :destroy, :publish, :wizard ]

      # GET /api/v1/sites
      def index
        @sites = policy_scope(Site).includes(:template)
        render json: @sites, each_serializer: SiteSerializer
      end

      # GET /api/v1/sites/:id
      def show
        authorize @site
        render json: @site, serializer: SiteSerializer, include: [ :locations, :events ]
      end

      # GET /api/v1/sites/by-slug/:slug
      def show_by_slug
        @site = Site.published.find_by!(slug: params[:slug])

        if @site.password_protected? && !session_authorized?(@site)
          render json: { password_required: true }, status: :unauthorized
          return
        end

        render json: @site, serializer: PublicSiteSerializer
      end

      # POST /api/v1/sites
      def create
        # Check site limit before creating
        unless current_user.can_create_site?
          render json: {
            error: "Site limit reached",
            limit: current_user.sites_limit,
            used: current_user.sites.count,
            upgrade_required: true
          }, status: :forbidden
          return
        end

        @site = current_user.sites.build(site_params)
        authorize @site

        if @site.save
          render json: @site, serializer: SiteSerializer, status: :created
        else
          render json: { errors: @site.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # PUT /api/v1/sites/:id
      def update
        authorize @site

        # Check custom domain permission
        if params.dig(:site, :custom_domain).present? && !current_user.can_use_custom_domain
          render json: {
            error: "Le domaine personnalisé n'est pas disponible avec votre plan",
            code: "custom_domain_not_available",
            upgrade_required: true,
            current_plan: current_user.plan
          }, status: :forbidden
          return
        end

        if @site.update(site_params)
          render json: @site, serializer: SiteSerializer
        else
          render json: { errors: @site.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # DELETE /api/v1/sites/:id
      def destroy
        authorize @site
        @site.destroy
        head :no_content
      end

      # POST /api/v1/sites/:id/publish
      def publish
        authorize @site

        # B2B users with active subscription can publish
        # B2C Premium users can publish (user-level premium)
        # B2C Free users need to upgrade to premium first
        can_publish = current_user.b2b? && current_user.has_active_subscription? ||
                      current_user.premium? ||
                      current_user.admin?

        unless can_publish
          render json: {
            error: "Passez au plan Premium pour publier votre site",
            code: "upgrade_required",
            upgrade_required: true,
            current_plan: current_user.plan
          }, status: :payment_required
          return
        end

        @site.update!(is_published: true)
        render json: @site, serializer: SiteSerializer
      end

      # POST /api/v1/sites/:id/check_password
      def check_password
        @site = Site.find(params[:id])

        if @site.authenticate(params[:password])
          session["site_#{@site.id}_authorized"] = true
          render json: { authorized: true }
        else
          render json: { authorized: false }, status: :unauthorized
        end
      end

      # GET /api/v1/sites/:id/wizard
      def wizard
        @site = Site.find(params[:id])
        authorize @site

        wizard = SiteWizardService.new(@site)

        render json: {
          steps: wizard.steps,
          current_step: wizard.current_step,
          progress: wizard.progress
        }
      end

      private

      def set_site
        @site = Site.find(params[:id])
      end

      def site_params
        params.require(:site).permit(
          :template_id, :partner1_name, :partner2_name,
          :wedding_date, :wedding_time, :story, :message,
          :password, :slug, :custom_domain,
          custom_colors: {}, custom_fonts: {}
        )
      end

      def session_authorized?(site)
        session["site_#{site.id}_authorized"] == true
      end
    end
  end
end
