# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # @display theme admin
  # The bar across the top of a page: a bar holds the account menu at its end; a plain bar takes the
  # page's surface and holds the front site's navigation. A sticky bar stays at the top.
  #
  # - Level: Atom
  # - Kind: Frames
  # - Used in: app/views/admin/shared/_header.html.erb, app/components/navigation_component.html.erb
  class TopbarComponentPreview < ViewComponent::Preview
    # The bar with the account menu at its end, as the admin header fills it.
    def default
      render_with_template
    end

    # The bar in each variant and position, with a line of text standing in for its content.
    # @display theme front
    # @param variant select {{ Ui::TopbarComponent::VARIANTS.keys }}
    # @param position select {{ Ui::TopbarComponent::POSITIONS.keys }}
    def variants(variant: :plain, position: :sticky)
      render(Ui::TopbarComponent.new(variant: variant.to_sym, position: position.to_sym)) { "TGDF" }
    end
  end
end
