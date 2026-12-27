# frozen_string_literal: true

module Ui
  # An option that stays pressed until it is pressed again: the ui-sdk Toggle around a native button. Pressed,
  # it takes the primary colour and cut corners, so its shape tells it apart as well. `count:` is how many
  # records the option holds. Several options sharing one value are a ToggleGroup.
  class ToggleComponent < ViewComponent::Base
    include LooksHelper

    def initialize(value:, count: nil, **html)
      super()
      @value = value
      @count = count
      @html = html
    end

    def call
      tag.ui_toggle(value: @value) do
        tag.button(safe_join([ content, (tag.span(@count, class: look(:toggle, :count)) if @count) ].compact, " "),
                   type: "button", **@html, class: look(:toggle, class: @html[:class]))
      end
    end
  end
end
