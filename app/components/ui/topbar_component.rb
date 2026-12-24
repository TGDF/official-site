# frozen_string_literal: true

module Ui
  # The bar across the top of a page. A bar lines its content up at its end over a raised fill
  # ruled off from the page; a plain bar takes the page's own surface, stays at the top as the page
  # scrolls and leaves its layout to the caller.
  class TopbarComponent < ViewComponent::Base
    include LooksHelper

    def initialize(variant: :bar, **html)
      super()
      @variant = variant
      @html = html
    end

    def call
      tag.header(content, **@html.except(:class), class: look(:topbar, variant: @variant, class: @html[:class]))
    end
  end
end
