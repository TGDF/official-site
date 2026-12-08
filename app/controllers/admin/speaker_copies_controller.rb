# frozen_string_literal: true

module Admin
  class SpeakerCopiesController < Admin::BaseController
    include SourceSites

    def new
      @source_site = @source_sites.find_by(id: params[:source_site_id])
      @speakers = source_rows(Speaker)
    end

    def create
      @source_site = @source_sites.find(params[:source_site_id])
      copies = Speaker.copy_from(@source_site, params[:speaker_ids])
      redirect_to admin_speakers_path, notice: t("admin.shared.notices.copy", site: @source_site.name, count: copies.size, model: Speaker.model_name.human)
    rescue ActiveRecord::RecordInvalid => e
      @failed_copy = e.record
      @speakers = source_rows(Speaker)
      render :new, status: :unprocessable_content
    end
  end
end
