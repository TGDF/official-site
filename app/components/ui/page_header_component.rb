# frozen_string_literal: true

module Ui
  # The title of a page, with an optional description, above its content. The page spaces it from what follows.
  class PageHeaderComponent < ViewComponent::Base
    def initialize(title:, description: nil)
      super()
      @title = title
      @description = description
    end

    def call
      tag.div(class: "flex flex-col gap-2 break-words") do
        safe_join([ render(Ui::HeadingComponent.new(level: 1, size: "xl")) { @title },
                    (render(Ui::TextComponent.new(size: :sm, tag: :p)) { @description } if @description) ].compact)
      end
    end
  end
end
