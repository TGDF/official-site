# frozen_string_literal: true

module Ui
  # The bar across the top of a page. A bar lines its content up at its end over a card surface
  # ruled off from the page; a plain bar takes the page's own surface and leaves its layout to the
  # caller. A sticky bar stays at the top as the page scrolls.
  class TopbarComponent < ViewComponent::Base
    include LooksHelper

    def initialize(variant: :bar, position: :static, **html)
      super()
      @variant = variant
      @position = position
      @html = html
    end

    def call
      tag.header(content, **@html.except(:class), class: look(:topbar, variant: @variant, position: @position, class: @html[:class]))
    end
  end
end
