# frozen_string_literal: true

module Ui
  # A record's state as a word behind a small square: filled in the state's colour (`success`), or hollow
  # for one not in effect yet (`muted`), such as a draft. The shape differs too, so the state never
  # rests on its colour alone.
  class StatusIndicatorComponent < ViewComponent::Base
    include LooksHelper

    def initialize(tone:, **html)
      super()
      @tone = tone
      @html = html
    end

    def call
      tag.span(content, **@html, class: look(:status_indicator, tone: @tone, class: @html[:class]))
    end
  end
end
