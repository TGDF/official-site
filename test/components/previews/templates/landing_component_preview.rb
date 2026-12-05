# frozen_string_literal: true

module Templates
  # @display theme front
  # A front page: a visually hidden h1 naming it, then sections one after another, each in the
  # page's container unless it runs the full width, as a band does.
  #
  # - Level: Template
  # - Used in: app/views/sponsors/index.html.erb; the other front pages are to fill it
  class LandingComponentPreview < ViewComponent::Preview
    # A section in the container, then one across the full width on the primary band.
    def default
      render_with_template
    end
  end
end
