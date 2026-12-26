# frozen_string_literal: true

module Ui
  # The trail of links from the home page to the page above the current one, which its own title names. It
  # wraps between crumbs on a narrow screen. A slash, hidden from assistive technology, follows every
  # crumb but the last.
  class BreadcrumbComponent < ViewComponent::Base
    include LooksHelper

    def initialize(breadcrumbs:)
      super()
      @links = breadcrumbs.reject(&:current?)
    end

    def render? = @links.any?

    def separator
      tag.span("/", class: look(:breadcrumb, :separator), aria: { hidden: true })
    end
  end
end
