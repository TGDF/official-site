# frozen_string_literal: true

module Ui
  # The title of a page, with an optional description, above its content.
  class PageHeaderComponent < ViewComponent::Base
    def initialize(title:, description: nil)
      super()
      @title = title
      @description = description
    end

    def call
      tag.div(class: "mb-6") do
        safe_join([ tag.h1(@title, class: "mb-2 text-xl font-semibold text-foreground"),
                    (tag.p(@description, class: "text-sm text-muted-foreground") if @description) ].compact)
      end
    end
  end
end
