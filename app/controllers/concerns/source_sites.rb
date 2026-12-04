# frozen_string_literal: true

# The other years an admin copies rows from; the current year is never one of them.
module SourceSites
  extend ActiveSupport::Concern

  included do
    before_action :find_source_sites
  end

  private

  def find_source_sites
    @source_sites = Site.where.not(id: current_site)
  end

  # The rows of +model+ the chosen source year published, or none before one is chosen.
  def source_rows(model)
    return [] unless @source_site

    ActsAsTenant.with_tenant(@source_site) { model.all.to_a }
  end
end
