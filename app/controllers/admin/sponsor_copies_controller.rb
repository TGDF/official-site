# frozen_string_literal: true

module Admin
  class SponsorCopiesController < Admin::BaseController
    include SourceSites

    def new
      @source_site = @source_sites.find_by(id: params[:source_site_id])
      @sponsors = source_rows(Sponsor)
    end

    def create
      @source_site = @source_sites.find(params[:source_site_id])
      Sponsor.copy_from(@source_site, params[:sponsor_ids], level: SponsorLevel.find_by(id: params[:level_id]))
      redirect_to admin_sponsors_path
    rescue ActiveRecord::RecordInvalid => e
      @failed_copy = e.record
      @sponsors = source_rows(Sponsor)
      render :new, status: :unprocessable_content
    end
  end
end
