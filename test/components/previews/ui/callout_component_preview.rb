# frozen_string_literal: true

module Ui
  # @logical_path molecules
  # What a page says first, on the year's dark panel over the foot of its slides.
  #
  # - Level: Molecule
  # - Kind: Cards
  # - Used in: app/components/hero_component.html.erb, app/components/sub_event_list_component.html.erb
  class CalloutComponentPreview < ViewComponent::Preview
    # As wide as its content from md. The page's slides stand before it.
    def default
      render_with_template
    end
  end
end
