# frozen_string_literal: true

module Ui
  # A page section under a centred section heading. The title may carry the highlight
  # markup the translations use, so it is sanitized rather than escaped.
  class SectionComponent < ViewComponent::Base
    def initialize(title:, **html)
      super()
      @title = title
      @html = html
    end

    def call
      tag.section(**@html) do
        tag.div(class: "container mx-auto text-center") do
          render(Ui::HeadingComponent.new(size: "4xl", class: "my-8")) { sanitize(@title) }
        end + content
      end
    end
  end
end
