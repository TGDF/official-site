# frozen_string_literal: true

module Ui
  # A heading, sized by what it names: a page (`lg`), a part of the page (`md`) or one record
  # (`sm`). The caller places it and names its level in the page outline. A visually
  # hidden heading gives a page with no visible title its place in the outline.
  class HeadingComponent < ViewComponent::Base
    include LooksHelper

    def initialize(level:, size:, tone: :inherit, visibility: :visible, align: :inherit, flow: :normal, **html)
      super()
      @level = level
      @axes = { size:, tone:, visibility:, align:, flow: }
      @html = html
    end

    def call
      content_tag(:"h#{@level}", content, **@html, class: look(:heading, **@axes, class: @html[:class]))
    end
  end
end
