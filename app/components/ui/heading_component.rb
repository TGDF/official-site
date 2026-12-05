# frozen_string_literal: true

module Ui
  # A heading at a type role; the caller places it, names its level in the page outline and
  # chooses the role, which sets its size, line height and weight (the `heading` look). A visually
  # hidden heading gives a page with no visible title its place in the outline.
  class HeadingComponent < ViewComponent::Base
    include LooksHelper

    def initialize(level:, role:, tone: :inherit, visibility: :visible, align: :inherit, flow: :normal, **html)
      super()
      @level = level
      @axes = { role:, tone:, visibility:, align:, flow: }
      @html = html
    end

    def call
      content_tag(:"h#{@level}", content, **@html, class: look(:heading, **@axes, class: @html[:class]))
    end
  end
end
