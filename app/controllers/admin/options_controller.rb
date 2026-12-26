# frozen_string_literal: true

module Admin
  # A page of the year's options. Each page of its own, such as the tickets', is a subclass naming the options it
  # shows and saves, so a page never touches what another holds.
  class OptionsController < Admin::BaseController
    class_attribute :options, default: %i[google slider survey theme].flat_map { SiteOption.names_in(it) }

    def edit; end

    def update
      return redirect_to({ action: :edit }, notice: notice_for(current_site)) if current_site.update(permitted_params)

      render :edit, status: :unprocessable_content
    end

    private

    def permitted_params = params.require(:site).permit(*options)
  end
end
