# frozen_string_literal: true

module Ui
  # @logical_path organisms
  # The bar across the top of an admin page, with its content lined up at its end.
  #
  # - Level: Organism
  # - Kind: Frames
  # - Used in: app/views/admin/shared/_header.html.erb
  class TopbarComponentPreview < ViewComponent::Preview
    # The bar with the account menu at its end.
    def default
      render_with_template
    end
  end
end
