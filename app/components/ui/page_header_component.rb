# frozen_string_literal: true

module Ui
  # The title of a page, with an optional description, above its content. The page spaces it from what follows.
  # The description reads at body size on a page, or as a caption under a title that stands alone on
  # a card, as the sign-in's.
  class PageHeaderComponent < ViewComponent::Base
    include LooksHelper

    def initialize(title:, description: nil, context: :page)
      super()
      @title = title
      @description = description
      @context = context
    end

    def call
      tag.div(class: look(:page_header)) do
        safe_join([ render(Ui::HeadingComponent.new(level: 1, role: :headline)) { @title },
                    (tag.p(@description, class: look(:page_header, :description, context: @context)) if @description) ].compact)
      end
    end
  end
end
