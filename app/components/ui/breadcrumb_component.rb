# frozen_string_literal: true

module Ui
  # The trail of links from the home page to the current page, on a muted Surface. The trail wraps
  # between crumbs on a narrow screen, and a long crumb such as a news title breaks inside itself.
  # A slash, hidden from assistive technology, follows every crumb but the last.
  class BreadcrumbComponent < ViewComponent::Base
    include LooksHelper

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
      return render(Ui::TextComponent.new(aria: { current: "page" })) { link.text } if link.current?

      render(Ui::LinkComponent.new(href: link.url, variant: :emphasis)) { link.text }
    end

    def separator
      tag.span("/", class: look(:breadcrumb, :separator), aria: { hidden: true })
    end
  end
end
