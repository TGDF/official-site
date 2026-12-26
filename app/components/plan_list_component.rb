# frozen_string_literal: true

# PlanList: the offers of one kind on the muted strip, under a section title: the given plans, the
# streaming tracks while the site streams, or a pass for each ticket type the year prices. A year with none of
# them says its tickets are to be announced.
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

    passes.any? ? :ticket : :participate
  end

  # The streams or the passes the year's options name, when no plans are given.
  def offers
    return StreamingTrackComponent.with_collection([ 1, 2, 3 ], site: @site) if @site.streaming_enabled?

    PassComponent.with_collection(passes, site: @site) if passes.any?
  end

  def section_content
    offers || Ui::EmptyStateComponent.new(variant: :offset, description: t("shared.to_be_announced"), class: "lg:col-span-3").with_content(t(".empty"))
  end

  # The ticket types with a price.
  def passes = @passes ||= Settings.ticket.types.select { |type| @site.public_send(:"ticket_#{type}_price").to_i.positive? }
end
