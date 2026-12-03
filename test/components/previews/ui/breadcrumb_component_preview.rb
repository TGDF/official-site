# frozen_string_literal: true

module Ui
  # @display theme front
  # The trail of links from the home page to the current page, shown under the front-site navigation.
  #
  # - Level: Element
  # - Kind: Frames
  # - Used in: app/views/layouts/application.html.erb
  class BreadcrumbComponentPreview < ViewComponent::Preview
    Crumb = Struct.new(:text, :url, :current?)

    # One level under the home page; the current page is plain text.
    def default
      render(Ui::BreadcrumbComponent.new(breadcrumbs: [ Crumb.new("首頁", "#", false), Crumb.new("講者", "#", true) ]))
    end

    # Two levels under the home page, so a linked crumb sits between the ends.
    def nested
      render(Ui::BreadcrumbComponent.new(breadcrumbs: [ Crumb.new("首頁", "#", false), Crumb.new("講者", "#", false),
                                                        Crumb.new("王小明", "#", true) ]))
    end
  end
end
