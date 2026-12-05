# frozen_string_literal: true

module Ui
  # A titled section of a front page: a centred heading at the display role and the given outline
  # level, above its content. The title may carry the highlight markup the translations use, so it
  # is sanitized rather than escaped.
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
          render(Ui::HeadingComponent.new(level: @level, role: :display, class: "my-8")) { sanitize(@title) }
        end + content
      end
    end
  end
end
