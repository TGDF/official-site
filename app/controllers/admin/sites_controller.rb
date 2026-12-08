# frozen_string_literal: true

module Admin
  class SitesController < Admin::BaseController
    skip_before_action :require_tenant_site!
    before_action :require_super_admin!
    before_action :find_site, only: %i[edit update destroy]

    def index
      @sites = Site.all
    end

    def new
      @site = Site.new
    end

    def edit; end

    def create
      Mobility.with_locale(I18n.default_locale) do
        @site = Site.new(site_params)
        return redirect_to(admin_sites_path, notice: notice_for(@site)) if @site.save

        render :new, status: :unprocessable_content
      end
    end

    def update
      Mobility.with_locale(admin_current_resource_locale) do
        return redirect_to(admin_sites_path, notice: notice_for(@site)) if @site.update(site_params)

        render :edit, status: :unprocessable_content
      end
    end

    def destroy
      # TODO: Add error message if destroy failed
      @site.destroy
      redirect_to admin_sites_path, notice: notice_for(@site)
    end

    protected

    def site_params
      params.require(:site).permit(:name, :domain, :logo, :description, :figure)
    end

    def find_site
      @site = Site.find(params[:id])
    end
  end
end
