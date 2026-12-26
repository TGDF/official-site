# frozen_string_literal: true

module Ui
  # A heading, sized by what it names: a front page at its top (`display`), a page (`lg`), a part of the page (`md`) or one record
  # (`sm`). `tone: :muted` names what is not announced yet. The caller names its level in the page outline, and places, aligns or hides it
  # through `class:`.
  class HeadingComponent < ViewComponent::Base
    include LooksHelper

    def initialize(level:, size:, tone: :inherit, **html)
      super()
      @level = level
      @axes = { size:, tone: }
      @html = html
    end

    def call
      content_tag(:"h#{@level}", content, **@html, class: look(:heading, **@axes, class: @html[:class]))
    end
  end
end
