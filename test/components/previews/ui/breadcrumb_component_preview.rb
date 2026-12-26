# frozen_string_literal: true

module Ui
  # @logical_path molecules
  # The trail of links from the home page to the page above the current one, shown over a page's title.
  # On a narrow screen the trail wraps between crumbs.
  #
  # - Level: Molecule
  # - Kind: Frames
  # - Used in: app/components/hero_component.html.erb
  class BreadcrumbComponentPreview < ViewComponent::Preview
    Crumb = Struct.new(:text, :url, :current?)

    # A page one level under the home page, which its title names.
    def default
      render(Ui::BreadcrumbComponent.new(breadcrumbs: [ Crumb.new("首頁", "#", false), Crumb.new("講者", "#", true) ]))
    end

    # Two levels under the home page, so a slash stands between the crumbs.
    def nested
      render(Ui::BreadcrumbComponent.new(breadcrumbs: [ Crumb.new("首頁", "#", false), Crumb.new("講者", "#", false),
                                                        Crumb.new("王小明", "#", true) ]))
    end
  end
end
