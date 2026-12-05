# frozen_string_literal: true

module Ui
  # A titled section of a front page: a centred heading at the display role and the given outline
  # level, above its content. The title may carry the highlight markup the translations use, so it
  # is sanitized rather than escaped. A section led by a figure, as the home page's about, shows the
  # figure across the page and its content as prose in the page's container under it.
  class SectionComponent < ViewComponent::Base
    include LooksHelper

    renders_one :figure

    def initialize(title:, level:, **html)
      super()
      @title = title
      @level = level
      @html = html
    end

    def call
      tag.section(**@html.except(:class), class: look(:section, class: @html[:class])) do
        tag.div(class: look(:section, :heading_row)) do
          render(Ui::HeadingComponent.new(level: @level, role: :display)) { sanitize(@title) }
        end + body
      end
    end

    private

    # The content runs first, as it is where a caller fills the figure.
    def body
      text = content
      return text unless figure?

      tag.div { safe_join([ figure, tag.div(text, class: look(:section, :prose_body)) ]) }
    end
  end
end
