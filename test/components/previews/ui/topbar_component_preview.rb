# frozen_string_literal: true

module Ui
  # @logical_path organisms
  # The bar across the top of an admin page, in the year's dark colour.
  #
  # - Level: Organism
  # - Kind: Frames
  # - Used in: app/views/admin/shared/_header.html.erb
  class TopbarComponentPreview < ViewComponent::Preview
    # The bar with the site switch at its start and the account menu at its end.
    def default
      render_with_template
    end
  end
end
