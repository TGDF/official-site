# frozen_string_literal: true

module Ui
  # The bar across the top of a page. The admin's lines its content up at the end of the content
  # area; the front site's plain bar takes the page's own surface and leaves its layout to the caller.
  class TopbarComponent < ViewComponent::Base
    VARIANTS = {
      admin: "flex h-16 items-center justify-end gap-4 border-b border-border bg-card px-6",
      plain: "bg-background"
    }.freeze

    def initialize(variant: :admin, **html)
      super()
      @variant = variant
      @html = html
    end

    def call
      tag.header(content, **@html, class: class_names(VARIANTS.fetch(@variant), @html[:class]))
    end
  end
end
