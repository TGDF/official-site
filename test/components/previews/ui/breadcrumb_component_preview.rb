# frozen_string_literal: true

module Ui
  # @display theme front
  # The trail of links from the home page to the current page, shown under the front-site navigation.
  # On a narrow screen the trail wraps between crumbs and a long title breaks inside itself.
  #
  # - Level: Element
  # - Kind: Frames
  # - Used in: app/views/layouts/application.html.erb
  class BreadcrumbComponentPreview < ViewComponent::Preview
    Crumb = Struct.new(:text, :url, :current?)

    # One level under the home page; the current page is plain text marked aria-current.
    def default
      render(Ui::BreadcrumbComponent.new(breadcrumbs: [ Crumb.new("首頁", "#", false), Crumb.new("講者", "#", true) ]))
    end

    # Two levels under the home page, so a linked crumb sits between the ends.
    def nested
      render(Ui::BreadcrumbComponent.new(breadcrumbs: [ Crumb.new("首頁", "#", false), Crumb.new("講者", "#", false),
                                                        Crumb.new("王小明", "#", true) ]))
    end

    # A news article: its title is the current crumb and is often longer than a phone screen.
    def news_article
      title = "2026 台北遊戲開發者論壇獨立遊戲空間徵件開跑，即日起至五月底開放報名"
      render(Ui::BreadcrumbComponent.new(breadcrumbs: [ Crumb.new("首頁", "#", false), Crumb.new("最新消息", "#", false),
                                                        Crumb.new(title, "#", true) ]))
    end

    # One level under the home page in the admin theme, as a shared part shows in each theme.
    # @display theme admin
    def admin
      default
    end
  end
end
