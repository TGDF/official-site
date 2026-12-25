# frozen_string_literal: true

module Ui
  # The title of a page, with an optional description, above its content. The page spaces it from what follows.
  class PageHeaderComponent < ViewComponent::Base
    include LooksHelper

    def initialize(title:, description: nil)
      super()
      @title = title
      @description = description
    end

    def call
      tag.div(class: look(:page_header)) do
        safe_join([ render(Ui::HeadingComponent.new(level: 1, size: :lg)) { @title },
                    (tag.p(@description, class: look(:page_header, :description)) if @description) ].compact)
      end
    end
  end
end
