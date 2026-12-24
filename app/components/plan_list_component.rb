# frozen_string_literal: true

# PlanList: the offers of one kind on the primary strip, under a section title: the given plans, the
# streaming tracks while the site streams, or the ticket passes.
class PlanListComponent < ViewComponent::Base
  include LooksHelper

  def initialize(site:, **html)
    super()
    @site = site
    @html = html
  end

  def section_name
    return :participate if content?
    return :streaming if @site.streaming_enabled?

    :ticket
  end

  def section_content
    return StreamingTrackComponent.with_collection([ 1, 2, 3 ], site: @site) if @site.streaming_enabled?

    PassComponent.with_collection(Settings.ticket.types, site: @site)
  end
end
