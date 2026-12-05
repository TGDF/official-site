# frozen_string_literal: true

module Ui
  # @display theme admin
  # The bar across the top of a page: the admin's holds the account menu at its end; the front
  # site's plain bar holds the navigation.
  #
  # - Level: Element
  # - Kind: Frames
  # - Used in: app/views/admin/shared/_header.html.erb, app/components/navigation_component.html.erb
  class TopbarComponentPreview < ViewComponent::Preview
    # The bar with the account menu at its end, as the admin header fills it.
    def default
      render_with_template
    end

    # The bar in each variant, with a line of text standing in for its content.
    # @display theme front
    # @param variant select {{ Ui::TopbarComponent::VARIANTS.keys }}
    def variants(variant: :plain)
      render(Ui::TopbarComponent.new(variant: variant.to_sym)) { "TGDF" }
    end
  end
end
