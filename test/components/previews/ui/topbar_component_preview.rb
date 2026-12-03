# frozen_string_literal: true

module Ui
  # @display theme admin
  # The bar across the top of the admin content area, holding the account menu at its end.
  #
  # - Level: Element
  # - Kind: Frames
  # - Used in: app/views/admin/shared/_header.html.erb
  class TopbarComponentPreview < ViewComponent::Preview
    # The bar with an empty start and the account menu at the end, as the admin header fills it.
    def default
      render_with_template
    end
  end
end
