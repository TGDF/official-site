# frozen_string_literal: true

module Ui
  # @display theme front
  # A full-width strip in the primary colour, behind a partner level name or a block of plans.
  #
  # - Level: Element
  # - Kind: Frames
  # - Used in: app/components/partner_group_component.html.erb, app/components/plan_list_component.html.erb,
  #   app/views/speakers/show.html.erb
  class BandComponentPreview < ViewComponent::Preview
    # A heading strip, as a partner level shows its name.
    def default
      render(Ui::BandComponent.new(tag: :h1, class: "px-4 py-2")) { "Gold Partners" }
    end
  end
end
