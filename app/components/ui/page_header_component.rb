# frozen_string_literal: true

module Ui
  # The title of a page, with an optional description, above its content. The page spaces it from what follows.
  # The description reads at body size, or as a caption under a title that stands alone, as the sign-in's.
  class PageHeaderComponent < ViewComponent::Base
    def initialize(title:, description: nil, description_role: :body)
      super()
      @title = title
      @description = description
      @description_role = description_role
    end

    def call
      tag.div(class: "flex flex-col gap-2 break-words") do
        safe_join([ render(Ui::HeadingComponent.new(level: 1)) { @title },
                    (render(Ui::TextComponent.new(role: @description_role, tag: :p)) { @description } if @description) ].compact)
      end
    end
  end
end
