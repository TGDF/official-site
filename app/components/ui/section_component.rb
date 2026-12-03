# frozen_string_literal: true

module Ui
  # A page section under a centred, antialiased section heading at the given outline level. The title may
  # carry the highlight markup the translations use, so it is sanitized rather than escaped.
  class SectionComponent < ViewComponent::Base
    def initialize(title:, level:, **html)
      super()
      @title = title
      @level = level
      @html = html
    end

    def call
      tag.section(**@html, class: class_names("break-words", @html[:class])) do
        tag.div(class: "container mx-auto text-center") do
          render(Ui::HeadingComponent.new(level: @level, size: "4xl", class: "my-8 antialiased")) { sanitize(@title) }
        end + content
      end
    end
  end
end
