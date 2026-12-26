# frozen_string_literal: true

module Ui
  # A short label on a record, such as a session's tag; it says what the record is, never its status, which
  # is a StatusIndicator. `tone: :secondary` is for the one label a reader looks for, such as an
  # interpreted session's languages, and `icon:` leads it. It never breaks inside itself, and
  # its height is fixed, so Chinese and Latin labels stand level in any font.
  class BadgeComponent < ViewComponent::Base
    include LooksHelper

    def initialize(tone: :default, icon: nil, **html)
      super()
      @tone = tone
      @icon = icon
      @html = html
    end

    def call
      tag.span(safe_join([ (render(Ui::IconComponent.new(name: @icon)) if @icon), content ]), **@html, class: look(:badge, tone: @tone, class: @html[:class]))
    end
  end
end
