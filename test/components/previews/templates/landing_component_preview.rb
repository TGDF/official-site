# frozen_string_literal: true

module Templates
  # @display theme front
  # A front page: a visually hidden h1 naming it, then sections one after another, each in the
  # page's container unless it runs the full width, as a band does.
  #
  # - Level: Template
  # - Used in: every front page but a news article: app/views/pages, news/index, speakers, sponsors,
  #   agendas, night_market and indie_spaces
  class LandingComponentPreview < ViewComponent::Preview
    # A section in the container, then one across the full width on the primary band.
    def default
      render_with_template
    end
  end
end
