# frozen_string_literal: true

module Ui
  # The trail of links from the home page to the current page. The trail wraps between
  # crumbs on a narrow screen, and a long crumb such as a news title breaks inside itself.
  class BreadcrumbComponent < ViewComponent::Base
    CRUMB = "min-w-0 break-words not-last:after:ml-2 not-last:after:inline-block not-last:after:content-slash"
    LINK = "rounded text-primary hover:text-primary-hover #{States::FOCUS}".freeze

    delegate_missing_to :@breadcrumbs

    def initialize(breadcrumbs:)
      super()
      @breadcrumbs = breadcrumbs
    end

    def render?
      return false if current_page?("/")
      return false if content_for(:disable_breadcrumb).present?

      any?
    end

    def crumb(link)
      return tag.span(link.text, aria: { current: "page" }) if link.current?

      link_to link.text, link.url, class: LINK
    end
  end
end
