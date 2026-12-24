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

    # The front's bar, which its navigation fills. It has no rule or height of its own and stays at the top while the page scrolls.
    # @display theme front
    def plain
      render_with_template(template: "ui/nav_item_component_preview/navigation",
                           locals: { primary: { "講者" => :current, "議程" => "/agenda" } })
    end
  end
end
