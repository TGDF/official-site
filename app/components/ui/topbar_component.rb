# frozen_string_literal: true

module Ui
  # The bar across the top of an admin page, with its content lined up at its end.
  class TopbarComponent < ViewComponent::Base
    include LooksHelper

    def initialize(**html)
      super()
      @html = html
    end

    def call
      tag.header(content, **@html.except(:class), class: look(:topbar, class: @html[:class]))
    end
  end
end
