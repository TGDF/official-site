# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # @display theme admin
  # The bar across the top of a page: a bar holds the account menu at its end; a plain bar takes the
  # page's surface, stays at the top and holds the front site's navigation.
  #
  # - Level: Atom
  # - Kind: Frames
  # - Used in: app/views/admin/shared/_header.html.erb, app/components/navigation_component.html.erb
  class TopbarComponentPreview < ViewComponent::Preview
    # The bar with the account menu at its end, as the admin header fills it.
    def bar
      render_with_template
    end

    # The front's bar, with a line of text standing in for its navigation.
    # @display theme front
    def plain
      render(Ui::TopbarComponent.new(variant: :plain)) { "TGDF" }
    end
  end
end
