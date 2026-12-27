# frozen_string_literal: true

module Ui
  # An option that stays pressed until it is pressed again: the ui-sdk Toggle around a native button, which
  # reports a change as `pressedchange`. An option of a ToggleGroup is a word: pressed, it takes the primary
  # colour and cut corners, so its shape tells it apart as well, and `count:` is how many records it holds.
  # With an `icon:` it stands alone, such as the star that keeps a record; pressed, the icon is filled, and
  # its `aria: { label: }` names it.
  class ToggleComponent < ViewComponent::Base
    include LooksHelper

    def initialize(value: nil, count: nil, icon: nil, data: {}, **html)
      super()
      @value = value
      @count = count
      @icon = icon
      @data = data
      @html = html
    end

    def call
      tag.ui_toggle(value: @value, data: @data) do
        tag.button(label, type: "button", **@html, class: look(:toggle, variant: @icon ? :icon : :option, class: @html[:class]))
      end
    end

    private

    def label
      return render(IconComponent.new(name: @icon)) if @icon

      safe_join([ content, (tag.span(@count, class: look(:toggle, :count)) if @count) ].compact, " ")
    end
  end
end
